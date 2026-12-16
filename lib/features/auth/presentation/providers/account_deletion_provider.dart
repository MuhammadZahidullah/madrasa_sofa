import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:madrasa_soffa/features/auth/domain/entities/account_deletion_request.dart';
import 'package:madrasa_soffa/features/auth/domain/repositories/account_management_repository.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/process_account_deletion.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/request_account_deletion.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/watch_pending_deletion_requests.dart';

/// State for user-initiated account deletion: a user's own request (profile
/// screen) and the Admin / Super Admin list of pending requests.
///
/// Errors are [AccountManagementErrorCodes] values; the UI maps them to
/// localized messages with `accountActionErrorMessage`.
class AccountDeletionProvider extends ChangeNotifier {
  final RequestAccountDeletion requestAccountDeletion;
  final ProcessAccountDeletion processAccountDeletion;
  final WatchPendingDeletionRequests watchPendingDeletionRequests;

  AccountDeletionProvider({
    required this.requestAccountDeletion,
    required this.processAccountDeletion,
    required this.watchPendingDeletionRequests,
  });

  bool _isSubmitting = false;
  String? _error;
  List<AccountDeletionRequest> _requests = [];
  bool _isLoadingRequests = false;
  String? _requestsError;
  String? _processingUid;
  StreamSubscription<List<AccountDeletionRequest>>? _subscription;

  bool get isSubmitting => _isSubmitting;
  String? get error => _error;
  List<AccountDeletionRequest> get requests => List.unmodifiable(_requests);
  bool get isLoadingRequests => _isLoadingRequests;
  String? get requestsError => _requestsError;
  String? get processingUid => _processingUid;

  /// The signed-in user requests deletion of their own account. Returns true
  /// on success; the caller should then sign the user out.
  Future<bool> requestOwnDeletion() async {
    if (_isSubmitting) return false;
    _isSubmitting = true;
    _error = null;
    notifyListeners();
    try {
      await requestAccountDeletion.execute();
      return true;
    } catch (e) {
      _error = _errorCode(e);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Starts listening to pending requests of [institutionId] (all
  /// institutions when null, for a Super Admin).
  void watchRequests({String? institutionId}) {
    _subscription?.cancel();
    _isLoadingRequests = true;
    _requestsError = null;
    notifyListeners();
    _subscription = watchPendingDeletionRequests
        .execute(institutionId: institutionId)
        .listen(
      (requests) {
        _requests = requests;
        _isLoadingRequests = false;
        _requestsError = null;
        notifyListeners();
      },
      onError: (Object e) {
        _isLoadingRequests = false;
        _requestsError = AccountManagementErrorCodes.failed;
        notifyListeners();
      },
    );
  }

  void stopWatching() {
    _subscription?.cancel();
    _subscription = null;
  }

  /// Completes the pending request of [uid]. Returns true on success.
  Future<bool> processRequest(String uid) async {
    if (_processingUid != null) return false;
    _processingUid = uid;
    _error = null;
    notifyListeners();
    try {
      await processAccountDeletion.execute(uid);
      return true;
    } catch (e) {
      _error = _errorCode(e);
      return false;
    } finally {
      _processingUid = null;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _errorCode(Object e) {
    final message = e.toString().replaceFirst('Exception: ', '');
    const known = {
      AccountManagementErrorCodes.lastAdmin,
      AccountManagementErrorCodes.permissionDenied,
      AccountManagementErrorCodes.notFound,
      AccountManagementErrorCodes.adminRequestNeedsSuperAdmin,
      AccountManagementErrorCodes.requestNotPending,
    };
    return known.contains(message) ? message : AccountManagementErrorCodes.failed;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
