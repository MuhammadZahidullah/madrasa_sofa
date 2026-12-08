import '../entities/institution.dart';
import '../repositories/institution_repository.dart';

class GetInstitutions {
  final InstitutionRepository repository;

  GetInstitutions(this.repository);

  Future<List<Institution>> execute() async {
    return await repository.getInstitutions();
  }
}
