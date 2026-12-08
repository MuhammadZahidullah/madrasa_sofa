import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:madrasa_soffa/features/auth/domain/entities/app_user.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/login_user.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/logout_user.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/get_current_user.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/change_password.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/get_teacher_by_id.dart';

class AuthProvider with ChangeNotifier {
  final LoginUser _loginUser;
  final LogoutUser _logoutUser;
  final GetCurrentUser _getCurrentUser;
  final ChangePassword? _changePassword;
  final GetTeacherById? _getTeacherById;

  AuthProvider({
    required LoginUser loginUser,
    required LogoutUser logoutUser,
    required GetCurrentUser getCurrentUser,
    ChangePassword? changePassword,
    GetTeacherById? getTeacherById,
  }) : _loginUser = loginUser,
       _logoutUser = logoutUser,
       _getCurrentUser = getCurrentUser,
       _changePassword = changePassword,
       _getTeacherById = getTeacherById;

  bool _isLoading = false;
  String? _errorMessage;
  AppUser? _appUser;
  bool _isProfileLoading = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  AppUser? get appUser => _appUser;
  bool get isProfileLoading => _isProfileLoading;
  String? get currentInstitutionId => _appUser?.institutionId;
  bool get isSuperAdmin => _appUser?.isSuperAdmin == true;

  User? get currentUser => FirebaseAuth.instance.currentUser;

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();
    _appUser = null;
    try {
      final user = await _loginUser.execute(email, password);
      if (user != null) {
        final success = await fetchProfile(user.uid);
        _setLoading(false);
        return success;
      }
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> fetchProfile(String uid) async {
    _isProfileLoading = true;
    notifyListeners();
    try {
      final profile = await _getCurrentUser.execute(uid);
      if (profile == null) {
        _errorMessage = 'profile-not-configured';
        _appUser = null;
        _isProfileLoading = false;
        notifyListeners();
        return false;
      }
      if (!profile.isActive) {
        _errorMessage = 'account-disabled';
        _appUser = null;
        _isProfileLoading = false;
        notifyListeners();
        return false;
      }
      if (!profile.isSuperAdmin &&
          !profile.isAdmin &&
          !profile.isTeacher &&
          !profile.isStudent) {
        _errorMessage = 'unknown-role';
        _appUser = null;
        _isProfileLoading = false;
        notifyListeners();
        return false;
      }

      if (!profile.isSuperAdmin) {
        final institutionId = profile.institutionId?.trim();
        if (institutionId == null || institutionId.isEmpty) {
          _errorMessage = 'institution-not-assigned';
          _appUser = null;
          _isProfileLoading = false;
          notifyListeners();
          return false;
        }
      }

      if (profile.isTeacher) {
        final teacherId = profile.teacherId?.trim();
        if (teacherId == null || teacherId.isEmpty) {
          _errorMessage = 'teacher-not-linked';
          _appUser = null;
          _isProfileLoading = false;
          notifyListeners();
          return false;
        }

        if (_getTeacherById != null) {
          final teacher = await _getTeacherById.execute(teacherId);
          if (teacher == null) {
            _errorMessage = 'teacher-not-found';
            _appUser = null;
            _isProfileLoading = false;
            notifyListeners();
            return false;
          }

          if (!teacher.isActive) {
            _errorMessage = 'teacher-inactive';
            _appUser = null;
            _isProfileLoading = false;
            notifyListeners();
            return false;
          }
        }
      }

      _appUser = profile;
      _isProfileLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _appUser = null;
      final err = e.toString().replaceAll('Exception: ', '');
      if (err == 'permission-denied') {
        _errorMessage = 'permission-denied';
      } else {
        _errorMessage = 'profile-fetch-failed';
      }
      _isProfileLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _logoutUser.execute();
    _appUser = null;
    notifyListeners();
  }

  Future<bool> changePassword(String currentPassword, String newPassword) async {
    _setLoading(true);
    _clearError();
    try {
      if (_changePassword != null) {
        await _changePassword.execute(currentPassword, newPassword);
      } else {
        final user = currentUser;
        if (user == null || user.email == null) {
          throw Exception('user-not-logged-in');
        }
        final cred = EmailAuthProvider.credential(
          email: user.email!,
          password: currentPassword,
        );
        await user.reauthenticateWithCredential(cred);
        await user.updatePassword(newPassword);
      }
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        _errorMessage = 'wrong-current-password';
      } else if (e.code == 'weak-password') {
        _errorMessage = 'weak-password';
      } else if (e.code == 'requires-recent-login') {
        _errorMessage = 'requires-recent-login';
      } else if (e.code == 'too-many-requests') {
        _errorMessage = 'too-many-requests';
      } else if (e.code == 'network-request-failed') {
        _errorMessage = 'network-error';
      } else {
        _errorMessage = e.code;
      }
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
