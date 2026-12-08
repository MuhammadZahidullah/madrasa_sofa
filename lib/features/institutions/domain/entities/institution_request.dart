class InstitutionRequest {
  final String id;
  final String name;
  final String contactPerson;
  final String email;
  final String phone;
  final String address;
  final String institutionType; // 'madrasa' | 'school'
  final String status; // 'pending' | 'approved' | 'rejected'
  final DateTime createdAt;
  final String? approvedInstitutionId;
  final String? rejectionReason;

  const InstitutionRequest({
    required this.id,
    required this.name,
    required this.contactPerson,
    required this.email,
    required this.phone,
    required this.address,
    required this.institutionType,
    this.status = 'pending',
    required this.createdAt,
    this.approvedInstitutionId,
    this.rejectionReason,
  });

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  InstitutionRequest copyWith({
    String? id,
    String? name,
    String? contactPerson,
    String? email,
    String? phone,
    String? address,
    String? institutionType,
    String? status,
    DateTime? createdAt,
    String? approvedInstitutionId,
    String? rejectionReason,
  }) {
    return InstitutionRequest(
      id: id ?? this.id,
      name: name ?? this.name,
      contactPerson: contactPerson ?? this.contactPerson,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      institutionType: institutionType ?? this.institutionType,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      approvedInstitutionId: approvedInstitutionId ?? this.approvedInstitutionId,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }
}
