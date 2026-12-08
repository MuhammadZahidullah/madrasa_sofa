import '../repositories/institution_repository.dart';

class AddInstitution {
  final InstitutionRepository repository;

  AddInstitution(this.repository);

  Future<void> execute({
    required String name,
    String? code,
    required String contactEmail,
    String? phone,
  }) async {
    await repository.addInstitution(
      name: name,
      code: code,
      contactEmail: contactEmail,
      phone: phone,
    );
  }

  Future<void> call({
    required String name,
    String? code,
    required String contactEmail,
    String? phone,
  }) async {
    await execute(
      name: name,
      code: code,
      contactEmail: contactEmail,
      phone: phone,
    );
  }
}
