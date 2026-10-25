import 'package:cloud_firestore/cloud_firestore.dart';

class TeacherClassAccessModel {
  final String teacherId;
  final String classId;
  final bool isActive;
  final DateTime updatedAt;

  TeacherClassAccessModel({
    required this.teacherId,
    required this.classId,
    required this.isActive,
    required this.updatedAt,
  });

  static String generateId(String teacherId, String classId) {
    return '${teacherId}_$classId';
  }

  Map<String, dynamic> toFirestore() {
    return {
      'teacherId': teacherId,
      'classId': classId,
      'isActive': isActive,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
