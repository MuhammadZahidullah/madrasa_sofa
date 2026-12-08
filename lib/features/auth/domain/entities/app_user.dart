class AppUser {
  final String uid;
  final String name;
  final String email;
  final String role;
  final bool isActive;
  final String? teacherId;
  final String? studentId;
  final String? classId;
  final String? institutionId;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
    this.teacherId,
    this.studentId,
    this.classId,
    this.institutionId,
  });

  bool get isSuperAdmin =>
      role == 'superAdmin' ||
      role.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]'), '') == 'superadmin';
  bool get isAdmin =>
      role == 'admin' ||
      role.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]'), '') == 'admin';
  bool get isTeacher =>
      role == 'teacher' ||
      role.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]'), '') == 'teacher';
  bool get isStudent =>
      role == 'student' ||
      role.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]'), '') == 'student';

  AppUser copyWith({
    String? uid,
    String? name,
    String? email,
    String? role,
    bool? isActive,
    String? teacherId,
    String? studentId,
    String? classId,
    String? institutionId,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      teacherId: teacherId ?? this.teacherId,
      studentId: studentId ?? this.studentId,
      classId: classId ?? this.classId,
      institutionId: institutionId ?? this.institutionId,
    );
  }
}
