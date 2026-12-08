import '../entities/exam.dart';

abstract class ExamRepository {
  Future<List<Exam>> getExams({bool onlyActive = false});
  Future<Exam?> getExamById(String id);
  Future<void> addExam(Exam exam);
  Future<void> updateExam(Exam exam);
  Future<void> deleteExam(String id);
}
