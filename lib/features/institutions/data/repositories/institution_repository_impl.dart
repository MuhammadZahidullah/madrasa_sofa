import '../../domain/entities/institution.dart';
import '../../domain/entities/institution_request.dart';
import '../../domain/repositories/institution_repository.dart';
import '../datasources/institution_remote_data_source.dart';
import '../models/institution_request_model.dart';

class InstitutionRepositoryImpl implements InstitutionRepository {
  final InstitutionRemoteDataSource remoteDataSource;

  InstitutionRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Institution>> getInstitutions() async {
    return await remoteDataSource.getInstitutions();
  }

  @override
  Future<Institution?> getInstitutionById(String institutionId) async {
    return await remoteDataSource.getInstitutionById(institutionId);
  }

  @override
  Future<void> addInstitution({
    required String name,
    String? code,
    required String contactEmail,
    String? phone,
  }) async {
    await remoteDataSource.addInstitution(
      name: name,
      code: code,
      contactEmail: contactEmail,
      phone: phone,
    );
  }

  @override
  Future<void> createInstitutionAdmin({
    required String institutionId,
    required String name,
    required String email,
    required String password,
  }) async {
    await remoteDataSource.createInstitutionAdmin(
      institutionId: institutionId,
      name: name,
      email: email,
      password: password,
    );
  }

  @override
  Future<void> updateInstitutionStatus({
    required String institutionId,
    required bool isActive,
  }) async {
    await remoteDataSource.updateInstitutionStatus(
      institutionId: institutionId,
      isActive: isActive,
    );
  }

  @override
  Future<void> updateInstitutionApprovalStatus({
    required String institutionId,
    required String status,
  }) async {
    await remoteDataSource.updateInstitutionApprovalStatus(
      institutionId: institutionId,
      status: status,
    );
  }

  @override
  Future<void> submitInstitutionRequest(InstitutionRequest request) async {
    final model = request is InstitutionRequestModel
        ? request
        : InstitutionRequestModel.fromEntity(request);
    await remoteDataSource.submitInstitutionRequest(model);
  }

  @override
  Future<List<InstitutionRequest>> getInstitutionRequests() async {
    return await remoteDataSource.getInstitutionRequests();
  }

  @override
  Future<void> approveInstitutionRequest(InstitutionRequest request) async {
    final model = request is InstitutionRequestModel
        ? request
        : InstitutionRequestModel.fromEntity(request);
    await remoteDataSource.approveInstitutionRequest(model);
  }

  @override
  Future<void> rejectInstitutionRequest(String requestId, {String? reason}) async {
    await remoteDataSource.rejectInstitutionRequest(requestId, reason: reason);
  }
}
