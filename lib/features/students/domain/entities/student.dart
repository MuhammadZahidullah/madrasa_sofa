class Student {
  final String id;
  final String name;
  final String fatherName;
  final String classId;
  final String rollNumber;
  final String? phone;
  final String? address;
  final bool isActive;
  final DateTime createdAt;
  final String? authUid;
  final String? email;
  final String accountStatus; // 'active' or 'pending'
  final String? requestedByTeacherId;
  final double? customMonthlyFee;
  final String? institutionId;

  Student({
    required this.id,
    required this.name,
    required this.fatherName,
    required this.classId,
    required this.rollNumber,
    this.phone,
    this.address,
    this.isActive = true,
    required this.createdAt,
    this.authUid,
    this.email,
    this.accountStatus = 'active',
    this.requestedByTeacherId,
    this.customMonthlyFee,
    this.institutionId,
  });

  Student copyWith({
    String? id,
    String? name,
    String? fatherName,
    String? classId,
    String? rollNumber,
    String? phone,
    String? address,
    bool? isActive,
    DateTime? createdAt,
    String? authUid,
    String? email,
    String? accountStatus,
    String? requestedByTeacherId,
    double? customMonthlyFee,
    String? institutionId,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      fatherName: fatherName ?? this.fatherName,
      classId: classId ?? this.classId,
      rollNumber: rollNumber ?? this.rollNumber,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      authUid: authUid ?? this.authUid,
      email: email ?? this.email,
      accountStatus: accountStatus ?? this.accountStatus,
      requestedByTeacherId: requestedByTeacherId ?? this.requestedByTeacherId,
      customMonthlyFee: customMonthlyFee ?? this.customMonthlyFee,
      institutionId: institutionId ?? this.institutionId,
    );
  }
}
