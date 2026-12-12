import 'package:madrasa_soffa/features/auth/domain/repositories/account_management_repository.dart';

class PermanentlyDeleteAccount {
  final AccountManagementRepository repository;

  PermanentlyDeleteAccount(this.repository);

  Future<void> execute({
    required ManagedAccountType type,
    required String id,
  }) {
    return repository.permanentlyDeleteAccount(type: type, id: id);
  }
}
