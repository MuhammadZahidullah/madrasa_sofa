import 'package:cloud_firestore/cloud_firestore.dart';

class TeacherClassAccessModel {
  final String teacherId;
  final String classId;
  final List<String> subjectIds;
  final bool isActive;
  final DateTime updatedAt;
  final String? institutionId;

  TeacherClassAccessModel({
    required this.teacherId,
    required this.classId,
    this.subjectIds = const [],
    required this.isActive,
    required this.updatedAt,
    this.institutionId,
  });

  TeacherClassAccessModel copyWith({
    String? teacherId,
    String? classId,
    List<String>? subjectIds,
    bool? isActive,
    DateTime? updatedAt,
    String? institutionId,
  }) {
    return TeacherClassAccessModel(
      teacherId: teacherId ?? this.teacherId,
      classId: classId ?? this.classId,
      subjectIds: subjectIds ?? this.subjectIds,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
      institutionId: institutionId ?? this.institutionId,
    );
  }

  static String generateId(String teacherId, String classId) {
    return '${teacherId}_$classId';
  }

  factory TeacherClassAccessModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final rawSubjectIds = data['subjectIds'];
    List<String> parsedSubjectIds = [];
    if (rawSubjectIds is List) {
      parsedSubjectIds = rawSubjectIds.map((e) => e.toString()).toList();
    }
    return TeacherClassAccessModel(
      teacherId: data['teacherId']?.toString() ?? '',
      classId: data['classId']?.toString() ?? '',
      subjectIds: parsedSubjectIds,
      isActive: data['isActive'] == true,
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
      institutionId: data['institutionId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'teacherId': teacherId,
      'classId': classId,
      'subjectIds': subjectIds,
      'isActive': isActive,
      'updatedAt': Timestamp.fromDate(updatedAt),
      if (institutionId != null) 'institutionId': institutionId,
    };
  }
}

