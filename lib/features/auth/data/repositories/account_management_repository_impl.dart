import 'package:madrasa_soffa/features/auth/domain/entities/account_deletion_request.dart';
import 'package:madrasa_soffa/features/auth/data/datasources/account_management_remote_data_source.dart';
import 'package:madrasa_soffa/features/auth/domain/repositories/account_management_repository.dart';

class AccountManagementRepositoryImpl implements AccountManagementRepository {
  final AccountManagementRemoteDataSource remoteDataSource;

  AccountManagementRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> setAccountActiveStatus({
    required ManagedAccountType type,
    required String id,
    required bool isActive,
  }) {
    return remoteDataSource.setAccountStatus(
      type: type,
      id: id,
      isActive: isActive,
    );
  }

  @override
  Future<void> permanentlyDeleteAccount({
    required ManagedAccountType type,
    required String id,
  }) {
    return remoteDataSource.permanentlyDeleteAccount(type: type, id: id);
  }

  @override
  Future<void> requestOwnAccountDeletion() {
    return remoteDataSource.requestOwnAccountDeletion();
  }

  @override
  Future<void> processAccountDeletion(String uid) {
    return remoteDataSource.processAccountDeletion(uid);
  }

  @override
  Stream<List<AccountDeletionRequest>> watchPendingDeletionRequests({
    String? institutionId,
  }) {
    return remoteDataSource.watchPendingDeletionRequests(
      institutionId: institutionId,
    );
  }
}
