import '../repositories/institution_repository.dart';

class RejectInstitutionRequest {
  final InstitutionRepository repository;

  RejectInstitutionRequest(this.repository);

  Future<void> execute(String requestId, {String? reason}) async {
    return repository.rejectInstitutionRequest(requestId, reason: reason);
  }
}
