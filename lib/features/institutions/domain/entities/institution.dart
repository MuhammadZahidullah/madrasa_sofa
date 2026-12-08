class Institution {
  final String id;
  final String name;
  final String code;
  final String? contactEmail;
  final String? phone;
  final bool isActive;
  final String status; // 'pending' | 'approved' | 'rejected'
  final DateTime createdAt;

  const Institution({
    required this.id,
    required this.name,
    required this.code,
    this.contactEmail,
    this.phone,
    this.isActive = true,
    this.status = 'approved',
    required this.createdAt,
  });

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  Institution copyWith({
    String? id,
    String? name,
    String? code,
    String? contactEmail,
    String? phone,
    bool? isActive,
    String? status,
    DateTime? createdAt,
  }) {
    return Institution(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      contactEmail: contactEmail ?? this.contactEmail,
      phone: phone ?? this.phone,
      isActive: isActive ?? this.isActive,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

