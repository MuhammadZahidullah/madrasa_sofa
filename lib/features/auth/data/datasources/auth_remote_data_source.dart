import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:madrasa_soffa/features/auth/data/models/app_user_model.dart';

class AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;

  AuthRemoteDataSource({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  Future<User?> login(String email, String password) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      debugPrint('[AUTH] login FirebaseAuthException code: ${e.code}');
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        throw Exception('invalid-credentials');
      } else if (e.code == 'invalid-email') {
        throw Exception('invalid-email');
      } else {
        throw Exception('login-failed');
      }
    } catch (e) {
      debugPrint('[AUTH] login non-auth error: ${e.runtimeType}');
      throw Exception('login-failed');
    }
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    final user = _firebaseAuth.currentUser;
    if (user == null || user.email == null) {
      throw Exception('user-not-logged-in');
    }

    try {
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw Exception('wrong-current-password');
      } else if (e.code == 'weak-password') {
        throw Exception('weak-password');
      } else if (e.code == 'requires-recent-login') {
        throw Exception('requires-recent-login');
      } else if (e.code == 'too-many-requests') {
        throw Exception('too-many-requests');
      } else if (e.code == 'network-request-failed') {
        throw Exception('network-error');
      } else {
        throw Exception(e.code);
      }
    } catch (e) {
      throw Exception('password-change-failed');
    }
  }

  Future<AppUserModel?> getUserProfile(String uid) async {
    try {
      final docRef = FirebaseFirestore.instance.collection('users').doc(uid);
      
      // 1. Try cache first for immediate offline startup
      try {
        final cached = await docRef.get(const GetOptions(source: Source.cache));
        if (cached.exists && cached.data() != null) {
          return AppUserModel.fromJson(cached.data()!);
        }
      } catch (_) {
        // Not in cache, proceed to server
      }

      // 2. Try server with timeout
      final docSnapshot = await docRef.get().timeout(const Duration(seconds: 3));

      if (docSnapshot.exists && docSnapshot.data() != null) {
        return AppUserModel.fromJson(docSnapshot.data()!);
      }
      return null;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception('permission-denied');
      }
      // Fallback to cache if network fails
      try {
        final cached = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get(const GetOptions(source: Source.cache));
        if (cached.exists && cached.data() != null) {
          return AppUserModel.fromJson(cached.data()!);
        }
      } catch (_) {}
      throw Exception('profile-fetch-failed');
    } catch (e) {
      // If server timed out or failed, try cache fallback
      try {
        final cached = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get(const GetOptions(source: Source.cache));
        if (cached.exists && cached.data() != null) {
          return AppUserModel.fromJson(cached.data()!);
        }
      } catch (_) {}
      throw Exception('profile-fetch-failed');
    }
  }
}
