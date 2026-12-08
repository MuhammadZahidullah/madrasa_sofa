import '../entities/mark.dart';

abstract class MarksRepository {
  Future<List<Mark>> getMarksForClassSubjectExam({
    required String classId,
    required String subjectId,
    required String examId,
  });

  Future<List<Mark>> getMarksForStudent(String studentId);

  Future<List<Mark>> getMarksForClassAndExam({
    required String classId,
    required String examId,
  });

  Future<void> saveMarks(List<Mark> marks);
}
