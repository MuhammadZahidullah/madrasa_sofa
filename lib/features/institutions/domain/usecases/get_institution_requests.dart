import '../entities/institution_request.dart';
import '../repositories/institution_repository.dart';

class GetInstitutionRequests {
  final InstitutionRepository repository;

  GetInstitutionRequests(this.repository);

  Future<List<InstitutionRequest>> execute() async {
    return repository.getInstitutionRequests();
  }
}
