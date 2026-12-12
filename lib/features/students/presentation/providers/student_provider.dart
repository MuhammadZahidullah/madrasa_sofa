import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/student.dart';
import '../../domain/usecases/get_students.dart';
import '../../domain/usecases/get_students_by_class_id.dart';
import '../../domain/usecases/add_student.dart';
import '../../domain/usecases/update_student.dart';
import '../../domain/usecases/delete_student.dart';
import '../../domain/usecases/create_student_with_account.dart';
import '../../domain/usecases/get_pending_students.dart';
import '../../domain/usecases/approve_student_account.dart';
import 'package:madrasa_soffa/features/auth/domain/repositories/account_management_repository.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/set_account_active_status.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/permanently_delete_account.dart';

class StudentProvider extends ChangeNotifier {
  final GetStudents _getStudents;
  final GetStudentsByClassId? _getStudentsByClassId;
  final AddStudent _addStudent;
  final UpdateStudent _updateStudent;
  final DeleteStudent _deleteStudent;
  final CreateStudentWithAccount _createStudentWithAccount;
  final GetPendingStudents? _getPendingStudents;
  final ApproveStudentAccount? _approveStudentAccount;
  final SetAccountActiveStatus? _setAccountActiveStatus;
  final PermanentlyDeleteAccount? _permanentlyDeleteAccount;

  StudentProvider({
    required GetStudents getStudents,
    GetStudentsByClassId? getStudentsByClassId,
    required AddStudent addStudent,
    required UpdateStudent updateStudent,
    required DeleteStudent deleteStudent,
    required CreateStudentWithAccount createStudentWithAccount,
    GetPendingStudents? getPendingStudents,
    ApproveStudentAccount? approveStudentAccount,
    SetAccountActiveStatus? setAccountActiveStatus,
    PermanentlyDeleteAccount? permanentlyDeleteAccount,
  }) : _getStudents = getStudents,
       _getStudentsByClassId = getStudentsByClassId,
       _addStudent = addStudent,
       _updateStudent = updateStudent,
       _deleteStudent = deleteStudent,
       _createStudentWithAccount = createStudentWithAccount,
       _getPendingStudents = getPendingStudents,
       _approveStudentAccount = approveStudentAccount,
       _setAccountActiveStatus = setAccountActiveStatus,
       _permanentlyDeleteAccount = permanentlyDeleteAccount;

  List<Student> _students = [];
  List<Student> get students => _students;

  List<Student> _pendingStudents = [];
  List<Student> get pendingStudents => _pendingStudents;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> fetchStudents() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _students = List<Student>.from(await _getStudents.execute());
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchStudentsByClassId(String classId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (_getStudentsByClassId != null) {
        _students = List<Student>.from(await _getStudentsByClassId.execute(classId));
      } else {
        _students = List<Student>.from(await _getStudents.execute())
            .where((s) => s.classId == classId)
            .toList();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPendingStudents() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (_getPendingStudents != null) {
        _pendingStudents = List<Student>.from(await _getPendingStudents.execute());
      } else {
        _pendingStudents = _students.where((s) => s.accountStatus == 'pending').toList();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addStudent(Student student) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _addStudent.execute(student);
      final existingIndex = _students.indexWhere((s) => s.id == student.id);
      if (existingIndex != -1) {
        _students[existingIndex] = student;
      } else {
        _students.add(student);
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> approveStudentAccount({
    required Student student,
    required String password,
  }) async {
    if (_approveStudentAccount == null) {
      _error = 'Approval not supported';
      return false;
    }
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _approveStudentAccount.execute(
        student: student,
        password: password,
      );
      _pendingStudents.removeWhere((s) => s.id == student.id);
      final updatedStudent = Student(
        id: student.id,
        name: student.name,
        fatherName: student.fatherName,
        rollNumber: student.rollNumber,
        classId: student.classId,
        phone: student.phone,
        address: student.address,
        isActive: student.isActive,
        createdAt: student.createdAt,
        email: student.email,
        authUid: student.authUid,
        accountStatus: 'active',
        requestedByTeacherId: student.requestedByTeacherId,
      );
      final index = _students.indexWhere((s) => s.id == student.id);
      if (index != -1) {
        _students[index] = updatedStudent;
      }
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

  Future<bool> createStudentWithAccount({
    required Student student,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _createStudentWithAccount.execute(
        student: student,
        email: email,
        password: password,
      );
      _students = List<Student>.from(await _getStudents.execute());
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

  Future<bool> updateStudent(Student student) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final index = _students.indexWhere((s) => s.id == student.id);
      final previous = index != -1 ? _students[index] : null;

      // Profile fields are saved directly; isActive is not written here.
      await _updateStudent.execute(student);

      var saved = student;
      final statusChanged =
          previous != null && previous.isActive != student.isActive;
      if (statusChanged) {
        // Account status goes through the server so the login and users
        // record change together with the profile.
        if (_setAccountActiveStatus == null) {
          saved = student.copyWith(isActive: previous.isActive);
        } else {
          try {
            await _setAccountActiveStatus.execute(
              type: ManagedAccountType.student,
              id: student.id,
              isActive: student.isActive,
            );
          } catch (e) {
            _error = _errorCode(e);
            _replaceStudent(student.copyWith(isActive: previous.isActive));
            return false;
          }
        }
      }

      _replaceStudent(saved);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteStudent(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Soft delete: the student stays in the list as inactive so history
      // remains visible and the account can be reactivated.
      await _deleteStudent.execute(id);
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

  /// Deactivates (soft) or reactivates a student account.
  Future<bool> setStudentActive(String id, bool isActive) async {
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
        type: ManagedAccountType.student,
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

  /// Permanently deletes a deactivated student with no history. The server
  /// refuses active accounts and accounts with attendance, marks, fees or
  /// progress records.
  Future<bool> permanentlyDeleteStudent(String id) async {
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
        type: ManagedAccountType.student,
        id: id,
      );
      _students = _students.where((s) => s.id != id).toList();
      return true;
    } catch (e) {
      _error = _errorCode(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _replaceStudent(Student student) {
    final index = _students.indexWhere((s) => s.id == student.id);
    if (index != -1) {
      final updatedList = List<Student>.from(_students);
      updatedList[index] = student;
      _students = updatedList;
    }
  }

  void _setLocalActive(String id, bool isActive) {
    final index = _students.indexWhere((s) => s.id == id);
    if (index != -1) {
      _replaceStudent(_students[index].copyWith(isActive: isActive));
    }
  }

  static String _errorCode(Object e) =>
      e.toString().replaceFirst('Exception: ', '');
}
