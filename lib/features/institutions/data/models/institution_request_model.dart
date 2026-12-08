import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/institution_request.dart';

class InstitutionRequestModel extends InstitutionRequest {
  const InstitutionRequestModel({
    required super.id,
    required super.name,
    required super.contactPerson,
    required super.email,
    required super.phone,
    required super.address,
    required super.institutionType,
    super.status = 'pending',
    required super.createdAt,
    super.approvedInstitutionId,
    super.rejectionReason,
  });

  factory InstitutionRequestModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return InstitutionRequestModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      contactPerson: data['contactPerson'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      address: data['address'] as String? ?? '',
      institutionType: data['institutionType'] as String? ?? 'madrasa',
      status: data['status'] as String? ?? 'pending',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      approvedInstitutionId: data['approvedInstitutionId'] as String?,
      rejectionReason: data['rejectionReason'] as String?,
    );
  }

  factory InstitutionRequestModel.fromEntity(InstitutionRequest entity) {
    return InstitutionRequestModel(
      id: entity.id,
      name: entity.name,
      contactPerson: entity.contactPerson,
      email: entity.email,
      phone: entity.phone,
      address: entity.address,
      institutionType: entity.institutionType,
      status: entity.status,
      createdAt: entity.createdAt,
      approvedInstitutionId: entity.approvedInstitutionId,
      rejectionReason: entity.rejectionReason,
    );
  }

  Map<String, dynamic> toFirestoreCreate() {
    return <String, dynamic>{
      'name': name.trim(),
      'contactPerson': contactPerson.trim(),
      'email': email.trim().toLowerCase(),
      'phone': phone.trim(),
      'address': address.trim(),
      'institutionType': institutionType.trim().toLowerCase(),
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
