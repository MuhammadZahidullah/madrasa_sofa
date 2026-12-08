import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:madrasa_soffa/features/auth/domain/entities/app_user.dart';
import 'package:madrasa_soffa/features/auth/domain/repositories/auth_repository.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/get_current_user.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/login_user.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/logout_user.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/teachers/domain/entities/teacher.dart';
import 'package:madrasa_soffa/features/teachers/domain/repositories/teacher_repository.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/get_teacher_by_id.dart';

import 'package:madrasa_soffa/features/teaching_assignments/domain/entities/teaching_assignment.dart';

class FakeAuthRepository implements AuthRepository {
  final Map<String, AppUser> users = {};

  @override
  Future<AppUser?> getUserProfile(String uid) async {
    return users[uid];
  }

  @override
  Future<User?> login(String email, String password) async {
    return null;
  }

  @override
  Future<void> logout() async {}

  @override
  Future<void> changePassword(String currentPassword, String newPassword) async {}
}

class FakeTeacherRepository implements TeacherRepository {
  final Map<String, Teacher> teachers = {};
  bool throwPermissionDenied = false;

  @override
  Future<Teacher?> getTeacherById(String id) async {
    if (throwPermissionDenied) {
      throw Exception('permission-denied');
    }
    return teachers[id];
  }

  @override
  Future<List<Teacher>> getTeachers() async {
    return teachers.values.toList();
  }

  @override
  Future<void> addTeacher(Teacher teacher) async {
    teachers[teacher.id] = teacher;
  }

  @override
  Future<void> updateTeacher(Teacher teacher) async {
    teachers[teacher.id] = teacher;
  }

  @override
  Future<void> deleteTeacher(String id) async {
    teachers.remove(id);
  }

  @override
  Future<void> createTeacherWithAccount({
    required Teacher teacher,
    required String email,
    required String password,
    required List<TeachingAssignment> assignments,
  }) async {
    teachers[teacher.id] = teacher;
  }
}

void main() {
  group('AuthProvider Teacher Profile Validation', () {
    late FakeAuthRepository fakeAuthRepo;
    late FakeTeacherRepository fakeTeacherRepo;
    late AuthProvider authProvider;

    setUp(() {
      fakeAuthRepo = FakeAuthRepository();
      fakeTeacherRepo = FakeTeacherRepository();

      authProvider = AuthProvider(
        loginUser: LoginUser(fakeAuthRepo),
        logoutUser: LogoutUser(fakeAuthRepo),
        getCurrentUser: GetCurrentUser(fakeAuthRepo),
        getTeacherById: GetTeacherById(fakeTeacherRepo),
      );
    });

    test('Scenario A: Existing active teacher -> access allowed', () async {
      // 1. Synthetic setup
      const authUid = 'synthetic_active_teacher_uid';
      const teacherId = 'teacher_active_001';

      fakeAuthRepo.users[authUid] = AppUser(
        uid: authUid,
        name: 'Active Teacher',
        email: 'active@madrasa.test',
        role: 'teacher',
        isActive: true,
        teacherId: teacherId,
      );

      fakeTeacherRepo.teachers[teacherId] = Teacher(
        id: teacherId,
        name: 'Active Teacher',
        fatherName: 'Father One',
        assignedClassIds: ['class_1'],
        isActive: true,
        createdAt: DateTime.now(),
      );

      // 2. Execute fetchProfile
      final success = await authProvider.fetchProfile(authUid);

      // 3. Verify
      expect(success, isTrue);
      expect(authProvider.appUser, isNotNull);
      expect(authProvider.appUser!.uid, equals(authUid));
      expect(authProvider.appUser!.teacherId, equals(teacherId));
      expect(authProvider.errorMessage, isNull);
    });

    test('Scenario B: Inactive teacher profile -> access blocked', () async {
      // 1. Synthetic setup
      const authUid = 'synthetic_inactive_teacher_uid';
      const teacherId = 'teacher_inactive_002';

      fakeAuthRepo.users[authUid] = AppUser(
        uid: authUid,
        name: 'Inactive Teacher',
        email: 'inactive@madrasa.test',
        role: 'teacher',
        isActive: true,
        teacherId: teacherId,
      );

      // Profile exists but isActive is FALSE
      fakeTeacherRepo.teachers[teacherId] = Teacher(
        id: teacherId,
        name: 'Inactive Teacher',
        fatherName: 'Father Two',
        assignedClassIds: [],
        isActive: false,
        createdAt: DateTime.now(),
      );

      // 2. Execute fetchProfile
      final success = await authProvider.fetchProfile(authUid);

      // 3. Verify
      expect(success, isFalse);
      expect(authProvider.appUser, isNull, reason: 'Must not set appUser when teacher is inactive');
      expect(authProvider.errorMessage, equals('teacher-inactive'));
    });

    test('Scenario C: Missing teacher profile -> access blocked', () async {
      // 1. Synthetic setup
      const authUid = 'synthetic_missing_teacher_uid';
      const teacherId = 'teacher_does_not_exist_999';

      fakeAuthRepo.users[authUid] = AppUser(
        uid: authUid,
        name: 'Orphaned Teacher',
        email: 'orphan@madrasa.test',
        role: 'teacher',
        isActive: true,
        teacherId: teacherId,
      );

      // teachers collection does NOT have this document!

      // 2. Execute fetchProfile
      final success = await authProvider.fetchProfile(authUid);

      // 3. Verify
      expect(success, isFalse);
      expect(authProvider.appUser, isNull, reason: 'Must not set appUser when teacher is missing');
      expect(authProvider.errorMessage, equals('teacher-not-found'));
    });

    test('Scenario D: Unlinked teacher -> access blocked', () async {
      const authUid = 'synthetic_unlinked_teacher_uid';

      fakeAuthRepo.users[authUid] = AppUser(
        uid: authUid,
        name: 'Unlinked Teacher',
        email: 'unlinked@madrasa.test',
        role: 'teacher',
        isActive: true,
        teacherId: null,
      );

      final success = await authProvider.fetchProfile(authUid);

      expect(success, isFalse);
      expect(authProvider.appUser, isNull);
      expect(authProvider.errorMessage, equals('teacher-not-linked'));
    });

    test('Scenario E: Admin login -> access allowed and teacher check bypassed', () async {
      const authUid = 'synthetic_admin_uid';

      fakeAuthRepo.users[authUid] = AppUser(
        uid: authUid,
        name: 'Admin User',
        email: 'admin@madrasa.test',
        role: 'admin',
        isActive: true,
      );

      final success = await authProvider.fetchProfile(authUid);

      expect(success, isTrue);
      expect(authProvider.appUser, isNotNull);
      expect(authProvider.appUser!.role, equals('admin'));
      expect(authProvider.errorMessage, isNull);
    });

    test('Scenario F: Firestore permission-denied remains distinguishable', () async {
      const authUid = 'synthetic_perm_denied_teacher_uid';
      const teacherId = 'teacher_perm_denied';

      fakeAuthRepo.users[authUid] = AppUser(
        uid: authUid,
        name: 'Perm Denied Teacher',
        email: 'perm@madrasa.test',
        role: 'teacher',
        isActive: true,
        teacherId: teacherId,
      );

      fakeTeacherRepo.throwPermissionDenied = true;

      final success = await authProvider.fetchProfile(authUid);

      expect(success, isFalse);
      expect(authProvider.appUser, isNull);
      expect(authProvider.errorMessage, equals('permission-denied'));
    });
  });
}
