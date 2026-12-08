class Teacher {
  final String id;
  final String name;
  final String fatherName;
  final String? phone;
  final String? address;
  final String? qualification;
  final List<String> assignedClassIds;
  final bool isActive;
  final DateTime createdAt;
  final String? authUid;
  final String? email;
  final String? institutionId;

  Teacher({
    required this.id,
    required this.name,
    required this.fatherName,
    this.phone,
    this.address,
    this.qualification,
    required this.assignedClassIds,
    this.isActive = true,
    required this.createdAt,
    this.authUid,
    this.email,
    this.institutionId,
  });

  Teacher copyWith({
    String? id,
    String? name,
    String? fatherName,
    String? phone,
    String? address,
    String? qualification,
    List<String>? assignedClassIds,
    bool? isActive,
    DateTime? createdAt,
    String? authUid,
    String? email,
    String? institutionId,
  }) {
    return Teacher(
      id: id ?? this.id,
      name: name ?? this.name,
      fatherName: fatherName ?? this.fatherName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      qualification: qualification ?? this.qualification,
      assignedClassIds: assignedClassIds ?? this.assignedClassIds,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      authUid: authUid ?? this.authUid,
      email: email ?? this.email,
      institutionId: institutionId ?? this.institutionId,
    );
  }
}
