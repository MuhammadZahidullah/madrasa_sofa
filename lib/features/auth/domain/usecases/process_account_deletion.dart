import 'package:madrasa_soffa/features/auth/domain/repositories/account_management_repository.dart';

class ProcessAccountDeletion {
  final AccountManagementRepository repository;

  ProcessAccountDeletion(this.repository);

  Future<void> execute(String uid) => repository.processAccountDeletion(uid);
}
