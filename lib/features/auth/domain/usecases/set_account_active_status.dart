import 'package:madrasa_soffa/features/auth/domain/repositories/account_management_repository.dart';

class SetAccountActiveStatus {
  final AccountManagementRepository repository;

  SetAccountActiveStatus(this.repository);

  Future<void> execute({
    required ManagedAccountType type,
    required String id,
    required bool isActive,
  }) {
    return repository.setAccountActiveStatus(
      type: type,
      id: id,
      isActive: isActive,
    );
  }
}
