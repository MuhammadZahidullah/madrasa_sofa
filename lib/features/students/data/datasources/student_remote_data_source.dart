import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:madrasa_soffa/features/auth/data/models/app_user_model.dart';
import 'package:madrasa_soffa/features/auth/data/datasources/account_management_remote_data_source.dart';
import 'package:madrasa_soffa/features/auth/domain/repositories/account_management_repository.dart';
import '../models/student_model.dart';

typedef SecondaryAuthCreator = Future<FirebaseAuth> Function(String appName);

abstract class StudentRemoteDataSource {
  Future<List<StudentModel>> getStudents();
  Future<List<StudentModel>> getStudentsByClassId(String classId);
  Future<StudentModel> getStudentById(String id);
  Future<void> addStudent(StudentModel student);
  Future<void> updateStudent(StudentModel student);

  /// Soft delete: deactivates the student account on the server. The profile
  /// and all attendance, marks and fee history are kept.
  Future<void> deleteStudent(String id);
  Future<void> createStudentWithAccount({
    required StudentModel student,
    required String email,
    required String password,
  });
  Future<List<StudentModel>> getPendingStudents();
  Future<void> approveStudentAccount({
    required StudentModel student,
    required String password,
  });
}

class StudentRemoteDataSourceImpl implements StudentRemoteDataSource {
  final FirebaseFirestore firestore;
  final SecondaryAuthCreator? secondaryAuthCreator;
  final String? Function()? institutionIdResolver;
  final AccountManagementRemoteDataSource accountManagement;

  StudentRemoteDataSourceImpl({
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
  Future<List<StudentModel>> getStudents() async {
    final instId = _requireInstitutionId();
    final snapshot = await firestore
        .collection('students')
        .where('institutionId', isEqualTo: instId)
        .get();
    return snapshot.docs.map((doc) => StudentModel.fromFirestore(doc)).toList();
  }

  @override
  Future<List<StudentModel>> getStudentsByClassId(String classId) async {
    final instId = _requireInstitutionId();
    final query = firestore
        .collection('students')
        .where('institutionId', isEqualTo: instId)
        .where('classId', isEqualTo: classId);

    // 1. Try cache first for immediate offline rendering
    try {
      final cacheSnapshot = await query.get(const GetOptions(source: Source.cache));
      if (cacheSnapshot.docs.isNotEmpty) {
        return cacheSnapshot.docs.map((doc) => StudentModel.fromFirestore(doc)).toList();
      }
    } catch (_) {
      // Not in cache, proceed to server
    }

    try {
      final snapshot = await query.get().timeout(const Duration(seconds: 3));
      return snapshot.docs.map((doc) => StudentModel.fromFirestore(doc)).toList();
    } catch (e) {
      if (e is StateError) rethrow;
      // Fallback to cache if server timed out or failed
      try {
        final fallback = await query.get(const GetOptions(source: Source.cache));
        if (fallback.docs.isNotEmpty) {
          return fallback.docs.map((doc) => StudentModel.fromFirestore(doc)).toList();
        }
      } catch (_) {}

      throw Exception('no-offline-data');
    }
  }

  @override
  Future<StudentModel> getStudentById(String id) async {
    final instId = _requireInstitutionId();
    final doc = await firestore.collection('students').doc(id).get();
    if (!doc.exists) {
      throw Exception('Student not found');
    }
    final student = StudentModel.fromFirestore(doc);
    if (student.institutionId != instId) {
      throw StateError('Student does not belong to the current institution');
    }
    return student;
  }

  @override
  Future<void> addStudent(StudentModel student) async {
    final instId = _requireInstitutionId();
    final studentWithTenant = StudentModel(
      id: student.id,
      name: student.name,
      fatherName: student.fatherName,
      classId: student.classId,
      rollNumber: student.rollNumber,
      phone: student.phone,
      address: student.address,
      isActive: student.isActive,
      createdAt: student.createdAt,
      authUid: student.authUid,
      email: student.email,
      accountStatus: student.accountStatus,
      requestedByTeacherId: student.requestedByTeacherId,
      customMonthlyFee: student.customMonthlyFee,
      institutionId: instId,
    );
    final docRef = studentWithTenant.id.isEmpty
        ? firestore.collection('students').doc()
        : firestore.collection('students').doc(studentWithTenant.id);
    await docRef.set(studentWithTenant.toFirestore());
  }

  @override
  Future<void> updateStudent(StudentModel student) async {
    final instId = _requireInstitutionId();
    final docRef = firestore.collection('students').doc(student.id);
    final doc = await docRef.get();
    if (!doc.exists) {
      throw Exception('Student not found');
    }
    final existingData = doc.data() as Map<String, dynamic>? ?? {};
    final docInstitutionId = existingData['institutionId'] as String?;
    if (docInstitutionId != instId) {
      throw StateError('Cannot update student belonging to another institution');
    }

    final updateData = <String, dynamic>{
      'name': student.name,
      'fatherName': student.fatherName,
      'rollNumber': student.rollNumber,
      'phone': student.phone,
      'address': student.address,
      'email': student.email,
      // isActive is intentionally not written here. Account status is changed
      // only through the setAccountStatus Cloud Function, which keeps
      // students/, users/ and Firebase Auth in sync.
      'institutionId': instId,
    };
    if (student.customMonthlyFee != null) {
      updateData['customMonthlyFee'] = student.customMonthlyFee;
    }
    await docRef.update(updateData);
  }

  @override
  Future<void> deleteStudent(String id) async {
    _requireInstitutionId();
    // The server verifies the caller is an Admin of the student's institution.
    await accountManagement.setAccountStatus(
      type: ManagedAccountType.student,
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
    required String studentId,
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
        final existingStudentId = data?['studentId'];
        if (existingStudentId != null && existingStudentId.isNotEmpty) {
          if (existingStudentId == studentId) {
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
    required String studentId,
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
      recordsExist = checkDoc.exists && (data?['studentId'] == studentId);
    } catch (_) {
      try {
        final fallbackDoc = await firestore.collection('users').doc(authUid).get();
        verificationSucceeded = true;
        final data = fallbackDoc.data();
        recordsExist = fallbackDoc.exists && (data?['studentId'] == studentId);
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
      throw Exception('student-creation-uncertain');
    }
  }

  @override
  Future<void> createStudentWithAccount({
    required StudentModel student,
    required String email,
    required String password,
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
            studentId: student.id,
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

      final studentDocRef = student.id.isEmpty
          ? firestore.collection('students').doc()
          : firestore.collection('students').doc(student.id);
      final studentId = studentDocRef.id;

      // Check if this record is already fully committed
      try {
        final existingUserDoc = await firestore.collection('users').doc(authUid).get();
        if (existingUserDoc.exists && existingUserDoc.data()?['studentId'] == studentId) {
          debugPrint('Student account already linked and committed in Firestore.');
          return;
        }
      } catch (_) {}

      final studentWithAuth = StudentModel(
        id: studentId,
        name: student.name,
        fatherName: student.fatherName,
        classId: student.classId,
        rollNumber: student.rollNumber,
        phone: student.phone,
        address: student.address,
        isActive: student.isActive,
        createdAt: student.createdAt,
        authUid: authUid,
        email: email,
        institutionId: instId,
      );

      final userDocRef = firestore.collection('users').doc(authUid);
      final userModel = AppUserModel(
        uid: authUid,
        name: student.name,
        email: email,
        role: 'student',
        isActive: student.isActive,
        studentId: studentId,
        classId: student.classId,
        institutionId: instId,
      );

      final batch = firestore.batch();
      batch.set(studentDocRef, studentWithAuth.toFirestore());
      batch.set(userDocRef, userModel.toJson());

      try {
        await batch.commit();
      } catch (firestoreError) {
        await _handleFirestoreCommitError(
          firestoreError: firestoreError,
          credential: credential,
          authUid: authUid,
          studentId: studentId,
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

  @override
  Future<List<StudentModel>> getPendingStudents() async {
    final instId = _requireInstitutionId();
    final snapshot = await firestore
        .collection('students')
        .where('institutionId', isEqualTo: instId)
        .where('accountStatus', isEqualTo: 'pending')
        .get();
    return snapshot.docs.map((doc) => StudentModel.fromFirestore(doc)).toList();
  }

  @override
  Future<void> approveStudentAccount({
    required StudentModel student,
    required String password,
  }) async {
    final instId = _requireInstitutionId();
    if (student.email == null || student.email!.trim().isEmpty) {
      throw Exception('email-required');
    }
    final email = student.email!.trim();

    final existingDoc = await firestore.collection('students').doc(student.id).get();
    if (!existingDoc.exists) {
      throw Exception('student-not-found');
    }
    final existingData = existingDoc.data() ?? {};
    if (existingData['institutionId'] != instId) {
      throw StateError('Cannot approve student belonging to another institution');
    }
    if (existingData['accountStatus'] == 'active' && existingData['authUid'] != null) {
      throw Exception('account-already-approved');
    }

    FirebaseAuth? secondaryAuth;
    UserCredential? credential;
    final secondaryAppName = 'SecondaryAuthApp_Approve_${DateTime.now().millisecondsSinceEpoch}';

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
            studentId: student.id,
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

      final userDocRef = firestore.collection('users').doc(authUid);
      final userModel = AppUserModel(
        uid: authUid,
        name: student.name,
        email: email,
        role: 'student',
        // Mirror the student profile so a deactivated student is not given an
        // active login when their pending admission is approved.
        isActive: student.isActive,
        studentId: student.id,
        classId: student.classId,
        institutionId: instId,
      );

      final studentDocRef = firestore.collection('students').doc(student.id);

      final batch = firestore.batch();
      batch.set(userDocRef, userModel.toJson());
      batch.update(studentDocRef, {
        'authUid': authUid,
        'accountStatus': 'active',
      });

      try {
        await batch.commit();
      } catch (firestoreError) {
        await _handleFirestoreCommitError(
          firestoreError: firestoreError,
          credential: credential,
          authUid: authUid,
          studentId: student.id,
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
