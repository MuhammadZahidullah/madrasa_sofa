import '../repositories/institution_repository.dart';

class UpdateInstitutionApprovalStatus {
  final InstitutionRepository repository;

  UpdateInstitutionApprovalStatus(this.repository);

  Future<void> execute({
    required String institutionId,
    required String status,
  }) async {
    await repository.updateInstitutionApprovalStatus(
      institutionId: institutionId,
      status: status,
    );
  }

  Future<void> call({
    required String institutionId,
    required String status,
  }) async {
    await execute(
      institutionId: institutionId,
      status: status,
    );
  }
}
