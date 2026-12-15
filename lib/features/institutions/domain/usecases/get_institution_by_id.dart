import '../entities/institution.dart';
import '../repositories/institution_repository.dart';

class GetInstitutionById {
  final InstitutionRepository repository;

  GetInstitutionById(this.repository);

  Future<Institution?> execute(String institutionId) async {
    return await repository.getInstitutionById(institutionId);
  }
}
