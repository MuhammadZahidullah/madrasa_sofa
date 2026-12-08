import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/attendance.dart';

class AttendanceModel extends Attendance {
  AttendanceModel({
    required super.id,
    required super.studentId,
    required super.classId,
    required super.teacherId,
    required super.dateKey,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
    super.institutionId,
  });

  factory AttendanceModel.fromEntity(Attendance entity) {
    return AttendanceModel(
      id: entity.id,
      studentId: entity.studentId,
      classId: entity.classId,
      teacherId: entity.teacherId,
      dateKey: entity.dateKey,
      status: entity.status,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      institutionId: entity.institutionId,
    );
  }

  factory AttendanceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return AttendanceModel(
      id: doc.id,
      studentId: data['studentId'] as String? ?? '',
      classId: data['classId'] as String? ?? '',
      teacherId: data['teacherId'] as String? ?? '',
      dateKey: data['dateKey'] as String? ?? '',
      status: _parseStatus(data['status'] ?? data['isPresent']),
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
      institutionId: data['institutionId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'studentId': studentId,
      'classId': classId,
      'teacherId': teacherId,
      'dateKey': dateKey,
      'status': status.name.toLowerCase(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      if (institutionId != null) 'institutionId': institutionId,
    };
  }

  static AttendanceStatus _parseStatus(dynamic statusVal) {
    if (statusVal == null) {
      throw const FormatException('Attendance status cannot be null.');
    }
    if (statusVal is bool) {
      return statusVal ? AttendanceStatus.present : AttendanceStatus.absent;
    }
    final normalized = statusVal.toString().trim().toLowerCase();
    switch (normalized) {
      case 'present':
      case 'p':
        return AttendanceStatus.present;
      case 'absent':
      case 'a':
        return AttendanceStatus.absent;
      case 'leave':
      case 'l':
        return AttendanceStatus.leave;
      default:
        throw FormatException('Invalid or unsupported attendance status: $statusVal');
    }
  }
}
