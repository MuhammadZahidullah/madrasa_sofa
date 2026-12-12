import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/teacher.dart';
import '../../domain/usecases/get_teachers.dart';
import '../../domain/usecases/add_teacher.dart';
import '../../domain/usecases/update_teacher.dart';
import '../../domain/usecases/delete_teacher.dart';
import '../../domain/usecases/create_teacher_with_account.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/entities/teaching_assignment.dart';
import 'package:madrasa_soffa/features/auth/domain/repositories/account_management_repository.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/set_account_active_status.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/permanently_delete_account.dart';

class TeacherProvider extends ChangeNotifier {
  final GetTeachers _getTeachers;
  final AddTeacher _addTeacher;
  final UpdateTeacher _updateTeacher;
  final DeleteTeacher _deleteTeacher;
  final CreateTeacherWithAccount _createTeacherWithAccount;
  final SetAccountActiveStatus? _setAccountActiveStatus;
  final PermanentlyDeleteAccount? _permanentlyDeleteAccount;

  TeacherProvider({
    required GetTeachers getTeachers,
    required AddTeacher addTeacher,
    required UpdateTeacher updateTeacher,
    required DeleteTeacher deleteTeacher,
    required CreateTeacherWithAccount createTeacherWithAccount,
    SetAccountActiveStatus? setAccountActiveStatus,
    PermanentlyDeleteAccount? permanentlyDeleteAccount,
  }) : _getTeachers = getTeachers,
       _addTeacher = addTeacher,
       _updateTeacher = updateTeacher,
       _deleteTeacher = deleteTeacher,
       _createTeacherWithAccount = createTeacherWithAccount,
       _setAccountActiveStatus = setAccountActiveStatus,
       _permanentlyDeleteAccount = permanentlyDeleteAccount;

  List<Teacher> _teachers = [];
  List<Teacher> get teachers => _teachers;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> fetchTeachers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _teachers = List<Teacher>.from(await _getTeachers.execute());
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addTeacher(Teacher teacher) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _addTeacher.execute(teacher);
      _teachers = List<Teacher>.from(await _getTeachers.execute());
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createTeacherWithAccount({
    required Teacher teacher,
    required String email,
    required String password,
    required List<TeachingAssignment> assignments,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _createTeacherWithAccount.execute(
        teacher: teacher,
        email: email,
        password: password,
        assignments: assignments,
      );
      _teachers = List<Teacher>.from(await _getTeachers.execute());
      return true;
    } on FirebaseAuthException catch (e) {
      _error = e.code;
      return false;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateTeacher(Teacher teacher) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final index = _teachers.indexWhere((t) => t.id == teacher.id);
      final previous = index != -1 ? _teachers[index] : null;

      // Profile fields are saved directly; isActive is not written here.
      await _updateTeacher.execute(teacher);

      var saved = teacher;
      final statusChanged =
          previous != null && previous.isActive != teacher.isActive;
      if (statusChanged) {
        // Account status goes through the server so the login, users record
        // and class access change together.
        if (_setAccountActiveStatus == null) {
          saved = teacher.copyWith(isActive: previous.isActive);
        } else {
          try {
            await _setAccountActiveStatus.execute(
              type: ManagedAccountType.teacher,
              id: teacher.id,
              isActive: teacher.isActive,
            );
          } catch (e) {
            _error = _errorCode(e);
            _replaceTeacher(teacher.copyWith(isActive: previous.isActive));
            return false;
          }
        }
      }

      _replaceTeacher(saved);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Deactivates (soft) or reactivates a teacher account.
  Future<bool> setTeacherActive(String id, bool isActive) async {
    if (_setAccountActiveStatus == null) {
      _error = AccountManagementErrorCodes.failed;
      notifyListeners();
      return false;
    }
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _setAccountActiveStatus.execute(
        type: ManagedAccountType.teacher,
        id: id,
        isActive: isActive,
      );
      _setLocalActive(id, isActive);
      return true;
    } catch (e) {
      _error = _errorCode(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Permanently deletes a deactivated teacher with no history. The server
  /// refuses active accounts and accounts with attendance, marks or progress.
  Future<bool> permanentlyDeleteTeacher(String id) async {
    if (_permanentlyDeleteAccount == null) {
      _error = AccountManagementErrorCodes.failed;
      notifyListeners();
      return false;
    }
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _permanentlyDeleteAccount.execute(
        type: ManagedAccountType.teacher,
        id: id,
      );
      _teachers = _teachers.where((t) => t.id != id).toList();
      return true;
    } catch (e) {
      _error = _errorCode(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _replaceTeacher(Teacher teacher) {
    final index = _teachers.indexWhere((t) => t.id == teacher.id);
    if (index != -1) {
      final updatedList = List<Teacher>.from(_teachers);
      updatedList[index] = teacher;
      _teachers = updatedList;
    }
  }

  void _setLocalActive(String id, bool isActive) {
    final index = _teachers.indexWhere((t) => t.id == id);
    if (index != -1) {
      _replaceTeacher(_teachers[index].copyWith(isActive: isActive));
    }
  }

  static String _errorCode(Object e) =>
      e.toString().replaceFirst('Exception: ', '');

  Future<bool> deleteTeacher(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Soft delete: the teacher stays in the list as inactive so history
      // remains visible and the account can be reactivated.
      await _deleteTeacher.execute(id);
      _setLocalActive(id, false);
      return true;
    } catch (e) {
      _error = _errorCode(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Teacher? findDuplicateTeacher({
    required String name,
    required String fatherName,
  }) {
    final normalizedName = name.trim().toLowerCase();
    final normalizedFatherName = fatherName.trim().toLowerCase();

    for (final teacher in _teachers) {
      if (teacher.name.trim().toLowerCase() == normalizedName &&
          teacher.fatherName.trim().toLowerCase() == normalizedFatherName) {
        return teacher;
      }
    }
    return null;
  }
}
