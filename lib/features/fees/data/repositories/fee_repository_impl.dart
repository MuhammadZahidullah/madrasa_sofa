import '../../domain/entities/student_fee_report.dart';
import '../../domain/entities/fee_category.dart';
import '../../domain/entities/fee_payment.dart';
import '../../domain/entities/fee_structure.dart';
import '../../domain/entities/student_fee_override.dart';
import '../../domain/repositories/fee_repository.dart';
import '../datasources/fee_remote_data_source.dart';
import '../models/fee_category_model.dart';
import '../models/fee_payment_model.dart';
import '../models/fee_structure_model.dart';
import '../models/student_fee_override_model.dart';

class FeeRepositoryImpl
    implements FeeRepository, StudentFeeReportRepository {
  final FeeRemoteDataSource remoteDataSource;

  FeeRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<FeePayment>> getPaymentsByClassId(String classId) async {
    final models = await remoteDataSource.getPaymentsByClassId(classId);
    return List<FeePayment>.from(models);
  }

  @override
  Future<List<FeePayment>> getPaymentsByStudentId(String studentId) async {
    final models = await remoteDataSource.getPaymentsByStudentId(studentId);
    return List<FeePayment>.from(models);
  }

  @override
  Future<void> recordPayment(FeePayment payment) async {
    final model = FeePaymentModel.fromEntity(payment);
    await remoteDataSource.recordPayment(model);
  }

  @override
  Future<void> deletePayment(String paymentId) async {
    await remoteDataSource.deletePayment(paymentId);
  }

  @override
  Future<List<FeeCategory>> getFeeCategories() async {
    final models = await remoteDataSource.getFeeCategories();
    return List<FeeCategory>.from(models);
  }

  @override
  Future<FeeCategory> createFeeCategory(FeeCategory category) async {
    final model = FeeCategoryModel.fromEntity(category);
    return await remoteDataSource.createFeeCategory(model);
  }

  @override
  Future<void> updateFeeCategory(FeeCategory category) async {
    final model = FeeCategoryModel.fromEntity(category);
    await remoteDataSource.updateFeeCategory(model);
  }

  @override
  Future<void> setFeeCategoryActive(String categoryId, bool isActive) async {
    await remoteDataSource.setFeeCategoryActive(categoryId, isActive);
  }

  @override
  Future<List<FeeStructure>> getFeeStructures({String? classId}) async {
    final models = await remoteDataSource.getFeeStructures(classId: classId);
    return List<FeeStructure>.from(models);
  }

  @override
  Future<FeeStructure> createFeeStructure(FeeStructure structure) async {
    final model = FeeStructureModel.fromEntity(structure);
    return await remoteDataSource.createFeeStructure(model);
  }

  @override
  Future<void> updateFeeStructure(FeeStructure structure) async {
    final model = FeeStructureModel.fromEntity(structure);
    await remoteDataSource.updateFeeStructure(model);
  }

  @override
  Future<void> setFeeStructureActive(String structureId, bool isActive) async {
    await remoteDataSource.setFeeStructureActive(structureId, isActive);
  }

  @override
  Future<List<StudentFeeOverride>> getStudentFeeOverrides({
    String? studentId,
  }) async {
    final models =
        await remoteDataSource.getStudentFeeOverrides(studentId: studentId);
    return List<StudentFeeOverride>.from(models);
  }

  @override
  Future<StudentFeeOverride> createStudentFeeOverride(
    StudentFeeOverride override,
  ) async {
    final model = StudentFeeOverrideModel.fromEntity(override);
    return await remoteDataSource.createStudentFeeOverride(model);
  }

  @override
  Future<void> updateStudentFeeOverride(StudentFeeOverride override) async {
    final model = StudentFeeOverrideModel.fromEntity(override);
    await remoteDataSource.updateStudentFeeOverride(model);
  }

  @override
  Future<void> setStudentFeeOverrideActive(
    String overrideId,
    bool isActive,
  ) async {
    await remoteDataSource.setStudentFeeOverrideActive(overrideId, isActive);
  }

  @override
  Future<StudentFeeReportData> getStudentFeeReportData({
    required String studentId,
    required String classId,
  }) {
    final source = remoteDataSource;
    if (source case final StudentFeeReportRemoteDataSource reportSource) {
      return reportSource.getStudentFeeReportData(
        studentId: studentId,
        classId: classId,
      );
    }
    throw UnsupportedError('Fee report reads are not supported');
  }
}
