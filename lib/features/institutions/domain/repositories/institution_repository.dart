import '../entities/institution.dart';
import '../entities/institution_request.dart';

abstract class InstitutionRepository {
  Future<List<Institution>> getInstitutions();
  Future<Institution?> getInstitutionById(String institutionId);
  Future<void> addInstitution({
    required String name,
    String? code,
    required String contactEmail,
    String? phone,
  });
  Future<void> createInstitutionAdmin({
    required String institutionId,
    required String name,
    required String email,
    required String password,
  });
  Future<void> updateInstitutionStatus({
    required String institutionId,
    required bool isActive,
  });
  Future<void> updateInstitutionApprovalStatus({
    required String institutionId,
    required String status,
  });
  Future<void> submitInstitutionRequest(InstitutionRequest request);
  Future<List<InstitutionRequest>> getInstitutionRequests();
  Future<void> approveInstitutionRequest(InstitutionRequest request);
  Future<void> rejectInstitutionRequest(String requestId, {String? reason});
}
