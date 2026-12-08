import '../entities/fee_category.dart';
import '../entities/fee_payment.dart';
import '../entities/fee_structure.dart';
import '../entities/student_fee_override.dart';

abstract class FeeRepository {
  Future<List<FeePayment>> getPaymentsByClassId(String classId);
  Future<List<FeePayment>> getPaymentsByStudentId(String studentId);
  Future<void> recordPayment(FeePayment payment);
  Future<void> deletePayment(String paymentId);

  Future<List<FeeCategory>> getFeeCategories();
  Future<FeeCategory> createFeeCategory(FeeCategory category);
  Future<void> updateFeeCategory(FeeCategory category);
  Future<void> setFeeCategoryActive(String categoryId, bool isActive);

  Future<List<FeeStructure>> getFeeStructures({String? classId});
  Future<FeeStructure> createFeeStructure(FeeStructure structure);
  Future<void> updateFeeStructure(FeeStructure structure);
  Future<void> setFeeStructureActive(String structureId, bool isActive);

  Future<List<StudentFeeOverride>> getStudentFeeOverrides({String? studentId});
  Future<StudentFeeOverride> createStudentFeeOverride(
    StudentFeeOverride override,
  );
  Future<void> updateStudentFeeOverride(StudentFeeOverride override);
  Future<void> setStudentFeeOverrideActive(String overrideId, bool isActive);
}

