import '../repositories/institution_repository.dart';

class UpdateInstitutionStatus {
  final InstitutionRepository repository;

  UpdateInstitutionStatus(this.repository);

  Future<void> execute({
    required String institutionId,
    required bool isActive,
  }) async {
    await repository.updateInstitutionStatus(
      institutionId: institutionId,
      isActive: isActive,
    );
  }

  Future<void> call({
    required String institutionId,
    required bool isActive,
  }) async {
    await execute(
      institutionId: institutionId,
      isActive: isActive,
    );
  }
}
