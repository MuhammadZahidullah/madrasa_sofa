import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/student.dart';

class StudentModel extends Student {
  StudentModel({
    required super.id,
    required super.name,
    required super.fatherName,
    required super.classId,
    required super.rollNumber,
    super.phone,
    super.address,
    super.isActive = true,
    required super.createdAt,
    super.authUid,
    super.email,
    super.accountStatus = 'active',
    super.requestedByTeacherId,
    super.customMonthlyFee,
    super.institutionId,
  });

  factory StudentModel.fromEntity(Student student) {
    return StudentModel(
      id: student.id,
      name: student.name,
      fatherName: student.fatherName,
      classId: student.classId,
      rollNumber: student.rollNumber,
      phone: student.phone,
      address: student.address,
      isActive: student.isActive,
      createdAt: student.createdAt,
      authUid: student.authUid,
      email: student.email,
      accountStatus: student.accountStatus,
      requestedByTeacherId: student.requestedByTeacherId,
      customMonthlyFee: student.customMonthlyFee,
      institutionId: student.institutionId,
    );
  }

  factory StudentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StudentModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      fatherName: data['fatherName'] as String? ?? '',
      classId: data['classId'] as String? ?? '',
      rollNumber: data['rollNumber'] as String? ?? '',
      phone: data['phone'] as String?,
      address: data['address'] as String?,
      isActive: data['isActive'] as bool? ?? true,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      authUid: data['authUid'] as String?,
      email: data['email'] as String?,
      accountStatus: data['accountStatus'] as String? ?? 'active',
      requestedByTeacherId: data['requestedByTeacherId'] as String?,
      customMonthlyFee: (data['customMonthlyFee'] as num?)?.toDouble(),
      institutionId: data['institutionId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    final map = <String, dynamic>{
      'name': name,
      'fatherName': fatherName,
      'classId': classId,
      'rollNumber': rollNumber,
      'phone': phone,
      'address': address,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'accountStatus': accountStatus,
    };
    if (customMonthlyFee != null) map['customMonthlyFee'] = customMonthlyFee;
    if (authUid != null) map['authUid'] = authUid;
    if (email != null) map['email'] = email;
    if (requestedByTeacherId != null) {
      map['requestedByTeacherId'] = requestedByTeacherId;
    }
    if (institutionId != null) map['institutionId'] = institutionId;
    return map;
  }
}
