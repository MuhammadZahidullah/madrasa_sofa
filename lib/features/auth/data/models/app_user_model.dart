import 'package:madrasa_soffa/features/auth/domain/entities/app_user.dart';

class AppUserModel extends AppUser {
  AppUserModel({
    required super.uid,
    required super.name,
    required super.email,
    required super.role,
    required super.isActive,
    super.teacherId,
    super.studentId,
    super.classId,
    super.institutionId,
  });

  factory AppUserModel.fromJson(Map<String, dynamic> json) {
    bool parsedIsActive = false;
    if (json['isActive'] != null) {
      if (json['isActive'] is bool) {
        parsedIsActive = json['isActive'];
      } else if (json['isActive'] is String) {
        parsedIsActive = (json['isActive'] as String).toLowerCase() == 'true';
      }
    }

    final rawRole = json['role']?.toString().trim() ?? '';
    final normalized = rawRole.toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
    String parsedRole;
    if (normalized == 'superadmin') {
      parsedRole = 'superAdmin';
    } else if (normalized == 'admin') {
      parsedRole = 'admin';
    } else if (normalized == 'teacher') {
      parsedRole = 'teacher';
    } else if (normalized == 'student') {
      parsedRole = 'student';
    } else {
      parsedRole = rawRole;
    }

    return AppUserModel(
      uid: json['uid']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: parsedRole,
      isActive: parsedIsActive,
      teacherId: json['teacherId']?.toString(),
      studentId: json['studentId']?.toString(),
      classId: json['classId']?.toString(),
      institutionId: json['institutionId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
      'isActive': isActive,
      if (teacherId != null) 'teacherId': teacherId,
      if (studentId != null) 'studentId': studentId,
      if (classId != null) 'classId': classId,
      if (institutionId != null) 'institutionId': institutionId,
    };
  }

  factory AppUserModel.fromEntity(AppUser user) {
    return AppUserModel(
      uid: user.uid,
      name: user.name,
      email: user.email,
      role: user.role,
      isActive: user.isActive,
      teacherId: user.teacherId,
      studentId: user.studentId,
      classId: user.classId,
      institutionId: user.institutionId,
    );
  }
}
