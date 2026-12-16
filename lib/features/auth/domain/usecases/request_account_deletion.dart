import 'package:madrasa_soffa/features/auth/domain/repositories/account_management_repository.dart';

class RequestAccountDeletion {
  final AccountManagementRepository repository;

  RequestAccountDeletion(this.repository);

  Future<void> execute() => repository.requestOwnAccountDeletion();
}
