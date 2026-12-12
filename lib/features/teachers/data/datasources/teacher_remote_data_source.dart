import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/teacher_model.dart';
import 'package:madrasa_soffa/features/teaching_assignments/data/models/teaching_assignment_model.dart';
import 'package:madrasa_soffa/features/teaching_assignments/data/models/teacher_class_access_model.dart';
import 'package:madrasa_soffa/features/auth/data/models/app_user_model.dart';
import 'package:madrasa_soffa/features/auth/data/datasources/account_management_remote_data_source.dart';
import 'package:madrasa_soffa/features/auth/domain/repositories/account_management_repository.dart';

typedef SecondaryAuthCreator = Future<FirebaseAuth> Function(String appName);

abstract class TeacherRemoteDataSource {
  Future<List<TeacherModel>> getTeachers();
  Future<TeacherModel?> getTeacherById(String id);
  Future<void> addTeacher(TeacherModel teacher);
  Future<void> updateTeacher(TeacherModel teacher);

  /// Soft delete: deactivates the teacher account on the server. The profile,
  /// assignments and all history are kept so the account can be reactivated.
  Future<void> deleteTeacher(String id);
  Future<void> createTeacherWithAccount({
    required TeacherModel teacher,
    required String email,
    required String password,
    required List<TeachingAssignmentModel> assignments,
  });
}

class TeacherRemoteDataSourceImpl implements TeacherRemoteDataSource {
  final FirebaseFirestore firestore;
  final SecondaryAuthCreator? secondaryAuthCreator;
  final String? Function()? institutionIdResolver;
  final AccountManagementRemoteDataSource accountManagement;

  TeacherRemoteDataSourceImpl({
    required this.firestore,
    this.secondaryAuthCreator,
    this.institutionIdResolver,
    AccountManagementRemoteDataSource? accountManagement,
  }) : accountManagement =
           accountManagement ?? AccountManagementRemoteDataSourceImpl();

  String _requireInstitutionId() {
    final id = institutionIdResolver != null ? institutionIdResolver!() : null;
    if (id == null || id.trim().isEmpty) {
      throw StateError('Missing institution context');
    }
    return id.trim();
  }

  @override
  Future<List<TeacherModel>> getTeachers() async {
    final instId = _requireInstitutionId();
    final snapshot = await firestore
        .collection('teachers')
        .where('institutionId', isEqualTo: instId)
        .get();
    return snapshot.docs.map((doc) => TeacherModel.fromFirestore(doc)).toList();
  }

  @override
  Future<TeacherModel?> getTeacherById(String id) async {
    final docRef = firestore.collection('teachers').doc(id);

    // 1. Try cache first for immediate offline profile check
    try {
      final cachedDoc = await docRef.get(const GetOptions(source: Source.cache));
      if (cachedDoc.exists && cachedDoc.data() != null) {
        final teacher = TeacherModel.fromFirestore(cachedDoc);
        final instId = institutionIdResolver != null ? institutionIdResolver!() : null;
        if (instId != null && instId.isNotEmpty && teacher.institutionId != instId) {
          throw StateError('Teacher does not belong to the current institution');
        }
        return teacher;
      }
    } catch (e) {
      if (e is StateError) rethrow;
      // Not in cache, proceed to server
    }

    try {
      final doc = await docRef.get().timeout(const Duration(seconds: 3));
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      final teacher = TeacherModel.fromFirestore(doc);
      final instId = institutionIdResolver != null ? institutionIdResolver!() : null;
      if (instId != null && instId.isNotEmpty && teacher.institutionId != instId) {
        throw StateError('Teacher does not belong to the current institution');
      }
      return teacher;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception('permission-denied');
      }
      // Fallback to cache
      try {
        final cached = await docRef.get(const GetOptions(source: Source.cache));
        if (cached.exists && cached.data() != null) {
          return TeacherModel.fromFirestore(cached);
        }
      } catch (_) {}
      throw Exception('teacher-fetch-failed');
    } catch (e) {
      if (e is StateError) rethrow;
      // Fallback to cache if timeout occurs
      try {
        final cached = await docRef.get(const GetOptions(source: Source.cache));
        if (cached.exists && cached.data() != null) {
          return TeacherModel.fromFirestore(cached);
        }
      } catch (_) {}
      throw Exception('teacher-fetch-failed');
    }
  }

  @override
  Future<void> addTeacher(TeacherModel teacher) async {
    final instId = _requireInstitutionId();
    final teacherWithTenant = TeacherModel(
      id: teacher.id,
      name: teacher.name,
      fatherName: teacher.fatherName,
      phone: teacher.phone,
      address: teacher.address,
      qualification: teacher.qualification,
      assignedClassIds: teacher.assignedClassIds,
      isActive: teacher.isActive,
      createdAt: teacher.createdAt,
      authUid: teacher.authUid,
      email: teacher.email,
      institutionId: instId,
    );
    final docRef = teacherWithTenant.id.isEmpty
        ? firestore.collection('teachers').doc()
        : firestore.collection('teachers').doc(teacherWithTenant.id);
    await docRef.set(teacherWithTenant.toFirestore());
  }

  @override
  Future<void> updateTeacher(TeacherModel teacher) async {
    final instId = _requireInstitutionId();
    final docRef = firestore.collection('teachers').doc(teacher.id);
    final doc = await docRef.get();
    if (!doc.exists) {
      throw Exception('Teacher not found');
    }
    final existingData = doc.data() as Map<String, dynamic>? ?? {};
    final docInstitutionId = existingData['institutionId'] as String?;
    if (docInstitutionId != instId) {
      throw StateError('Cannot update teacher belonging to another institution');
    }

    final teacherWithTenant = TeacherModel(
      id: teacher.id,
      name: teacher.name,
      fatherName: teacher.fatherName,
      phone: teacher.phone,
      address: teacher.address,
      qualification: teacher.qualification,
      assignedClassIds: teacher.assignedClassIds,
      isActive: teacher.isActive,
      createdAt: teacher.createdAt,
      authUid: teacher.authUid,
      email: teacher.email,
      institutionId: instId,
    );
    // Account status is changed only through the setAccountStatus Cloud
    // Function, which keeps teachers/, users/ and Firebase Auth in sync.
    final updateData = teacherWithTenant.toFirestore()..remove('isActive');
    await docRef.update(updateData);
  }

  @override
  Future<void> deleteTeacher(String id) async {
    _requireInstitutionId();
    // The server verifies the caller is an Admin of the teacher's institution.
    await accountManagement.setAccountStatus(
      type: ManagedAccountType.teacher,
      id: id,
      isActive: false,
    );
  }

  Future<FirebaseAuth> _defaultSecondaryAuthCreator(String appName) async {
    FirebaseApp secondaryApp;
    try {
      secondaryApp = await Firebase.initializeApp(
        name: appName,
        options: Firebase.app().options,
      );
    } catch (_) {
      secondaryApp = Firebase.app(appName);
    }
    return FirebaseAuth.instanceFor(app: secondaryApp);
  }

  Future<void> _cleanupSecondaryAuth(FirebaseAuth auth) async {
    try {
      await auth.signOut();
    } catch (_) {}
    try {
      await auth.app.delete();
    } catch (_) {}
  }

  bool _isDefinitiveFirestoreRejection(Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
        case 'invalid-argument':
        case 'not-found':
        case 'already-exists':
        case 'failed-precondition':
        case 'resource-exhausted':
        case 'unauthenticated':
          return true;
        default:
          return false;
      }
    }
    return false;
  }

  Future<UserCredential?> _attemptInterruptedAccountRecovery({
    required FirebaseAuth secondaryAuth,
    required String email,
    required String password,
    required String teacherId,
  }) async {
    try {
      final signInCredential = await secondaryAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = signInCredential.user?.uid;
      if (uid == null || uid.isEmpty) return null;

      final userDoc = await firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        final data = userDoc.data();
        final existingTeacherId = data?['teacherId'];
        if (existingTeacherId != null && existingTeacherId.isNotEmpty) {
          if (existingTeacherId == teacherId) {
            return signInCredential;
          }
          return null;
        }
      }

      return signInCredential;
    } catch (_) {
      return null;
    }
  }

  Future<void> _handleFirestoreCommitError({
    required Object firestoreError,
    required UserCredential credential,
    required String authUid,
    required String teacherId,
  }) async {
    final isDefinitive = _isDefinitiveFirestoreRejection(firestoreError);

    if (isDefinitive) {
      try {
        await credential.user?.delete();
      } catch (deleteError) {
        debugPrint('Definitive rollback: failed to delete secondary auth user: $deleteError');
      }
      throw firestoreError;
    }

    bool recordsExist = false;
    bool verificationSucceeded = false;

    try {
      final checkDoc = await firestore
          .collection('users')
          .doc(authUid)
          .get(const GetOptions(source: Source.server));
      verificationSucceeded = true;
      final data = checkDoc.data();
      recordsExist = checkDoc.exists && (data?['teacherId'] == teacherId);
    } catch (_) {
      try {
        final fallbackDoc = await firestore.collection('users').doc(authUid).get();
        verificationSucceeded = true;
        final data = fallbackDoc.data();
        recordsExist = fallbackDoc.exists && (data?['teacherId'] == teacherId);
      } catch (_) {
        verificationSucceeded = false;
      }
    }

    if (verificationSucceeded && recordsExist) {
      debugPrint('Ambiguous commit outcome: records confirmed present in Firestore.');
      return;
    } else if (verificationSucceeded && !recordsExist) {
      try {
        await credential.user?.delete();
      } catch (deleteError) {
        debugPrint('Rollback after verified non-existence failed: $deleteError');
      }
      throw firestoreError;
    } else {
      debugPrint('Verification impossible. Preserving Auth user $authUid in incomplete state.');
      throw Exception('teacher-creation-uncertain');
    }
  }

  @override
  Future<void> createTeacherWithAccount({
    required TeacherModel teacher,
    required String email,
    required String password,
    required List<TeachingAssignmentModel> assignments,
  }) async {
    final instId = _requireInstitutionId();
    FirebaseAuth? secondaryAuth;
    UserCredential? credential;
    final secondaryAppName = 'SecondaryAuthApp_${DateTime.now().millisecondsSinceEpoch}';

    try {
      secondaryAuth = secondaryAuthCreator != null
          ? await secondaryAuthCreator!(secondaryAppName)
          : await _defaultSecondaryAuthCreator(secondaryAppName);

      try {
        credential = await secondaryAuth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } on FirebaseAuthException catch (authEx) {
        if (authEx.code == 'email-already-in-use') {
          final recovered = await _attemptInterruptedAccountRecovery(
            secondaryAuth: secondaryAuth,
            email: email,
            password: password,
            teacherId: teacher.id,
          );
          if (recovered != null) {
            credential = recovered;
          } else {
            rethrow;
          }
        } else {
          rethrow;
        }
      }

      final authUid = credential.user?.uid;
      if (authUid == null || authUid.isEmpty) {
        throw Exception('failed-to-get-uid');
      }

      final teacherDocRef = teacher.id.isEmpty
          ? firestore.collection('teachers').doc()
          : firestore.collection('teachers').doc(teacher.id);
      final teacherId = teacherDocRef.id;

      // Check if this record is already fully committed
      try {
        final existingUserDoc = await firestore.collection('users').doc(authUid).get();
        if (existingUserDoc.exists && existingUserDoc.data()?['teacherId'] == teacherId) {
          debugPrint('Teacher account already linked and committed in Firestore.');
          return;
        }
      } catch (_) {}

      final teacherWithAuth = TeacherModel(
        id: teacherId,
        name: teacher.name,
        fatherName: teacher.fatherName,
        phone: teacher.phone,
        address: teacher.address,
        qualification: teacher.qualification,
        assignedClassIds: teacher.assignedClassIds,
        isActive: teacher.isActive,
        createdAt: teacher.createdAt,
        authUid: authUid,
        email: email,
        institutionId: instId,
      );

      final userDocRef = firestore.collection('users').doc(authUid);
      final userModel = AppUserModel(
        uid: authUid,
        name: teacher.name,
        email: email,
        role: 'teacher',
        isActive: teacher.isActive,
        teacherId: teacherId,
        institutionId: instId,
      );

      final batch = firestore.batch();
      batch.set(teacherDocRef, teacherWithAuth.toFirestore());
      batch.set(userDocRef, userModel.toJson());

      final assignmentCollection = firestore.collection('teachingAssignments');
      for (final assignment in assignments) {
        final aDocRef = assignmentCollection.doc();
        final aModel = TeachingAssignmentModel(
          id: aDocRef.id,
          teacherId: teacherId,
          classId: assignment.classId,
          subjectId: assignment.subjectId,
          isActive: true,
          createdAt: assignment.createdAt,
          institutionId: instId,
        );
        batch.set(aDocRef, aModel.toFirestore());
      }

      final accessCollection = firestore.collection('teacherClassAccess');
      final activeAssignments = assignments.where((a) => a.isActive).toList();
      final activeClassIds = activeAssignments
          .map((a) => a.classId)
          .toSet();

      final now = DateTime.now();
      for (final classId in activeClassIds) {
        final accessId = TeacherClassAccessModel.generateId(teacherId, classId);
        final accessDocRef = accessCollection.doc(accessId);

        final subjectIdsForClass = activeAssignments
            .where((a) => a.classId == classId)
            .map((a) => a.subjectId)
            .toSet()
            .toList();

        final accessModel = TeacherClassAccessModel(
          teacherId: teacherId,
          classId: classId,
          subjectIds: subjectIdsForClass,
          isActive: true,
          updatedAt: now,
          institutionId: instId,
        );
        batch.set(accessDocRef, accessModel.toFirestore());
      }

      try {
        await batch.commit();
      } catch (firestoreError) {
        await _handleFirestoreCommitError(
          firestoreError: firestoreError,
          credential: credential,
          authUid: authUid,
          teacherId: teacherId,
        );
      }
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      rethrow;
    } finally {
      if (secondaryAuth != null) {
        await _cleanupSecondaryAuth(secondaryAuth);
      }
    }
  }
}
