import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/results/domain/entities/exam.dart';
import 'package:madrasa_soffa/features/results/domain/repositories/exam_repository.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/get_exams.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/add_exam.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/update_exam.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/delete_exam.dart';
import 'package:madrasa_soffa/features/results/presentation/providers/exam_provider.dart';

class FakeExamRepository implements ExamRepository {
  final List<Exam> exams = [];
  bool shouldThrow = false;

  @override
  Future<List<Exam>> getExams({bool onlyActive = false}) async {
    if (shouldThrow) throw Exception('Database error');
    if (onlyActive) return exams.where((e) => e.isActive).toList();
    return List.from(exams);
  }

  @override
  Future<Exam?> getExamById(String id) async {
    if (shouldThrow) throw Exception('Database error');
    try {
      return exams.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> addExam(Exam exam) async {
    if (shouldThrow) throw Exception('Database error');
    exams.add(exam);
  }

  @override
  Future<void> updateExam(Exam exam) async {
    if (shouldThrow) throw Exception('Database error');
    final idx = exams.indexWhere((e) => e.id == exam.id);
    if (idx != -1) exams[idx] = exam;
  }

  @override
  Future<void> deleteExam(String id) async {
    if (shouldThrow) throw Exception('Database error');
    exams.removeWhere((e) => e.id == id);
  }
}

void main() {
  late FakeExamRepository repo;
  late ExamProvider provider;

  final sampleExam = Exam(
    id: 'exam_1',
    nameEn: 'Midterm 2026',
    nameUr: 'مڈٹرم',
    nameAr: 'منتصف العام',
    examType: 'Term',
    academicYear: '2026-2027',
    startDate: DateTime(2026, 3, 1),
    endDate: DateTime(2026, 3, 10),
    totalMarks: 100,
    passingMarks: 40,
    isActive: true,
    createdAt: DateTime(2026, 1, 1),
  );

  setUp(() {
    repo = FakeExamRepository();
    provider = ExamProvider(
      getExams: GetExams(repo),
      addExam: AddExam(repo),
      updateExam: UpdateExam(repo),
      deleteExam: DeleteExam(repo),
    );
  });

  group('ExamProvider Tests', () {
    test('fetchExams loads exams successfully', () async {
      repo.exams.add(sampleExam);
      await provider.fetchExams();

      expect(provider.exams.length, 1);
      expect(provider.exams.first.id, 'exam_1');
      expect(provider.activeExams.length, 1);
      expect(provider.error, isNull);
    });

    test('addExam adds exam and updates list', () async {
      final success = await provider.addExam(sampleExam);

      expect(success, isTrue);
      expect(provider.exams.length, 1);
      expect(provider.getExamById('exam_1'), isNotNull);
    });

    test('updateExam updates exam properly', () async {
      repo.exams.add(sampleExam);
      await provider.fetchExams();

      final updated = sampleExam.copyWith(nameEn: 'Updated Midterm', totalMarks: 150);
      final success = await provider.updateExam(updated);

      expect(success, isTrue);
      expect(provider.getExamById('exam_1')?.nameEn, 'Updated Midterm');
      expect(provider.getExamById('exam_1')?.titleEn, 'Updated Midterm');
      expect(provider.getExamById('exam_1')?.totalMarks, 150);
    });

    test('deleteExam removes exam from list', () async {
      repo.exams.add(sampleExam);
      await provider.fetchExams();

      final success = await provider.deleteExam('exam_1');

      expect(success, isTrue);
      expect(provider.exams.isEmpty, isTrue);
      expect(provider.getExamById('exam_1'), isNull);
    });

    test('handles exceptions and stores error', () async {
      repo.shouldThrow = true;
      final success = await provider.addExam(sampleExam);

      expect(success, isFalse);
      expect(provider.error, contains('Database error'));
    });
  });
}
