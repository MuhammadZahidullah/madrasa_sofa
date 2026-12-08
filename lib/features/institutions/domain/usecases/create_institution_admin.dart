import '../repositories/institution_repository.dart';

class CreateInstitutionAdmin {
  final InstitutionRepository repository;

  CreateInstitutionAdmin(this.repository);

  Future<void> execute({
    required String institutionId,
    required String name,
    required String email,
    required String password,
  }) async {
    await repository.createInstitutionAdmin(
      institutionId: institutionId,
      name: name,
      email: email,
      password: password,
    );
  }

  Future<void> call({
    required String institutionId,
    required String name,
    required String email,
    required String password,
  }) async {
    await execute(
      institutionId: institutionId,
      name: name,
      email: email,
      password: password,
    );
  }
}
