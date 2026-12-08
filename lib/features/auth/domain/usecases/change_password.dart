import 'package:madrasa_soffa/features/auth/domain/repositories/auth_repository.dart';

class ChangePassword {
  final AuthRepository repository;

  ChangePassword(this.repository);

  Future<void> execute(String currentPassword, String newPassword) {
    return repository.changePassword(currentPassword, newPassword);
  }
}

