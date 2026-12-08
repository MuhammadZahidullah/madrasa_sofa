import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/fee_payment.dart';

class FeePaymentModel extends FeePayment {
  const FeePaymentModel({
    required super.id,
    required super.studentId,
    required super.classId,
    required super.amount,
    required super.date,
    required super.createdAt,
    super.recordedBy,
    super.institutionId,
    super.categoryId,
    super.billingMonth,
  });

  static String? _nonEmptyString(dynamic value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  factory FeePaymentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return FeePaymentModel(
      id: doc.id,
      studentId: data['studentId'] as String? ?? '',
      classId: data['classId'] as String? ?? '',
      amount: (data['amount'] as num?)?.toDouble() ?? 0.0,
      date: data['date'] as String? ?? '',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      recordedBy: data['recordedBy'] as String?,
      institutionId: data['institutionId'] as String?,
      categoryId: _nonEmptyString(data['categoryId']),
      billingMonth: _nonEmptyString(data['billingMonth']),
    );
  }

  Map<String, dynamic> toFirestore() {
    final map = <String, dynamic>{
      'studentId': studentId,
      'classId': classId,
      'amount': amount,
      'date': date,
      'createdAt': Timestamp.fromDate(createdAt),
    };
    if (recordedBy != null) {
      map['recordedBy'] = recordedBy;
    }
    if (institutionId != null) {
      map['institutionId'] = institutionId;
    }
    if (categoryId != null && categoryId!.trim().isNotEmpty) {
      map['categoryId'] = categoryId!.trim();
    }
    if (billingMonth != null && billingMonth!.trim().isNotEmpty) {
      map['billingMonth'] = billingMonth!.trim();
    }
    return map;
  }

  factory FeePaymentModel.fromEntity(FeePayment entity) {
    return FeePaymentModel(
      id: entity.id,
      studentId: entity.studentId,
      classId: entity.classId,
      amount: entity.amount,
      date: entity.date,
      createdAt: entity.createdAt,
      recordedBy: entity.recordedBy,
      institutionId: entity.institutionId,
      categoryId: entity.categoryId,
      billingMonth: entity.billingMonth,
    );
  }
}

