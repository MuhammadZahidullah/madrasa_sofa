import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/institution.dart';

class InstitutionModel extends Institution {
  const InstitutionModel({
    required super.id,
    required super.name,
    required super.code,
    super.contactEmail,
    super.phone,
    super.isActive = true,
    super.status = 'approved',
    required super.createdAt,
  });

  factory InstitutionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return InstitutionModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      code: data['code'] as String? ?? '',
      contactEmail: data['contactEmail'] as String?,
      phone: data['phone'] as String?,
      isActive: data['isActive'] as bool? ?? true,
      status: data['status'] as String? ?? 'approved',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  factory InstitutionModel.fromJson(Map<String, dynamic> json, {String? id}) {
    return InstitutionModel(
      id: id ?? (json['id'] as String? ?? ''),
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
      contactEmail: json['contactEmail'] as String?,
      phone: json['phone'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      status: json['status'] as String? ?? 'approved',
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : (json['createdAt'] != null
              ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
              : DateTime.now()),
    );
  }

  Map<String, dynamic> toFirestore() {
    return <String, dynamic>{
      'name': name,
      'code': code,
      if (contactEmail != null) 'contactEmail': contactEmail,
      if (phone != null) 'phone': phone,
      'isActive': isActive,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'code': code,
      if (contactEmail != null) 'contactEmail': contactEmail,
      if (phone != null) 'phone': phone,
      'isActive': isActive,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory InstitutionModel.fromEntity(Institution entity) {
    return InstitutionModel(
      id: entity.id,
      name: entity.name,
      code: entity.code,
      contactEmail: entity.contactEmail,
      phone: entity.phone,
      isActive: entity.isActive,
      status: entity.status,
      createdAt: entity.createdAt,
    );
  }
}

