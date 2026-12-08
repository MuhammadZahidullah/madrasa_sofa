import '../entities/institution_request.dart';
import '../repositories/institution_repository.dart';

class SubmitInstitutionRequest {
  final InstitutionRepository repository;

  SubmitInstitutionRequest(this.repository);

  Future<void> execute(InstitutionRequest request) async {
    return repository.submitInstitutionRequest(request);
  }
}
