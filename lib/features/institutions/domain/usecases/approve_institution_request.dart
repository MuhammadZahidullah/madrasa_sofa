import '../entities/institution_request.dart';
import '../repositories/institution_repository.dart';

class ApproveInstitutionRequest {
  final InstitutionRepository repository;

  ApproveInstitutionRequest(this.repository);

  Future<void> execute(InstitutionRequest request) async {
    return repository.approveInstitutionRequest(request);
  }
}
