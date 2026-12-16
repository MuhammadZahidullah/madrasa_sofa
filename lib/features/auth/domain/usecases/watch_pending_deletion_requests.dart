import 'package:madrasa_soffa/features/auth/domain/entities/account_deletion_request.dart';
import 'package:madrasa_soffa/features/auth/domain/repositories/account_management_repository.dart';

class WatchPendingDeletionRequests {
  final AccountManagementRepository repository;

  WatchPendingDeletionRequests(this.repository);

  Stream<List<AccountDeletionRequest>> execute({String? institutionId}) {
    return repository.watchPendingDeletionRequests(
      institutionId: institutionId,
    );
  }
}
