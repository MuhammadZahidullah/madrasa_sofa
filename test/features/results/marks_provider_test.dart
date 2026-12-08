import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/results/domain/entities/mark.dart';
import 'package:madrasa_soffa/features/results/domain/repositories/marks_repository.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/get_marks_for_class_subject_exam.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/get_marks_for_student.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/get_marks_for_class_and_exam.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/save_marks.dart';
import 'package:madrasa_soffa/features/results/presentation/providers/marks_provider.dart';

class FakeMarksRepository implements MarksRepository {
  final List<Mark> marks = [];
  bool shouldThrow = false;

  @override
  Future<List<Mark>> getMarksForClassSubjectExam({
    required String classId,
    required String subjectId,
    required String examId,
  }) async {
    if (shouldThrow) throw Exception('Firestore error');
    return marks
        .where((m) =>
            m.classId == classId &&
            m.subjectId == subjectId &&
            m.examId == examId)
        .toList();
  }

  @override
  Future<List<Mark>> getMarksForStudent(String studentId) async {
    if (shouldThrow) throw Exception('Firestore error');
    return marks.where((m) => m.studentId == studentId).toList();
  }

  @override
  Future<List<Mark>> getMarksForClassAndExam({
    required String classId,
    required String examId,
  }) async {
    if (shouldThrow) throw Exception('Firestore error');
    return marks
        .where((m) => m.classId == classId && m.examId == examId)
        .toList();
  }

  @override
  Future<void> saveMarks(List<Mark> newMarks) async {
    if (shouldThrow) throw Exception('Firestore error');
    for (final mark in newMarks) {
      final idx = marks.indexWhere((m) => m.id == mark.id);
      if (idx != -1) {
        marks[idx] = mark;
      } else {
        marks.add(mark);
      }
    }
  }
}

void main() {
  late FakeMarksRepository repo;
  late MarksProvider provider;

  final sampleMark = Mark(
    id: 'exam1_class1_subj1_student1',
    examId: 'exam1',
    classId: 'class1',
    subjectId: 'subj1',
    studentId: 'student1',
    teacherId: 'teacher1',
    obtainedMarks: 85,
    totalMarks: 100,
    isAbsent: false,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  setUp(() {
    repo = FakeMarksRepository();
    provider = MarksProvider(
      getMarksForClassSubjectExam: GetMarksForClassSubjectExam(repo),
      getMarksForStudent: GetMarksForStudent(repo),
      getMarksForClassAndExam: GetMarksForClassAndExam(repo),
      saveMarks: SaveMarks(repo),
    );
  });

  group('MarksProvider Tests', () {
    test('fetchMarksForClassSubjectExam fetches filtered marks', () async {
      repo.marks.add(sampleMark);
      await provider.fetchMarksForClassSubjectExam(
        classId: 'class1',
        subjectId: 'subj1',
        examId: 'exam1',
      );

      expect(provider.currentClassSubjectMarks.length, 1);
      expect(provider.currentClassSubjectMarks.first.obtainedMarks, 85);
    });

    test('fetchMarksForStudent fetches only student marks', () async {
      repo.marks.add(sampleMark);
      repo.marks.add(
        sampleMark.copyWith(
          id: 'exam1_class1_subj1_student2',
          studentId: 'student2',
          obtainedMarks: 70,
        ),
      );

      await provider.fetchMarksForStudent('student1');

      expect(provider.studentMarks.length, 1);
      expect(provider.studentMarks.first.studentId, 'student1');
      expect(provider.studentMarks.first.obtainedMarks, 85);
    });

    test('saveMarks saves batch and refreshes class marks', () async {
      final markToSave = sampleMark.copyWith(obtainedMarks: 95);
      final success = await provider.saveMarks([markToSave]);

      expect(success, isTrue);
      expect(provider.currentClassSubjectMarks.length, 1);
      expect(provider.currentClassSubjectMarks.first.obtainedMarks, 95);
    });

    test('handles exceptions gracefully and populates error string', () async {
      repo.shouldThrow = true;
      final success = await provider.saveMarks([sampleMark]);

      expect(success, isFalse);
      expect(provider.error, contains('Firestore error'));
    });
  });
}
