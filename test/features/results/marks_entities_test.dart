import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/results/domain/results_domain.dart';

void main() {
  group('Mark Entity Tests', () {
    test('generates deterministic document ID matching examId_classId_subjectId_studentId', () {
      final docId = Mark.generateId(
        examId: 'exam_2026_midterm',
        classId: 'class_1',
        subjectId: 'subj_quran',
        studentId: 'student_101',
      );

      expect(docId, 'exam_2026_midterm_class_1_subj_quran_student_101');
    });

    test('deterministic ID is consistent across multiple calls with same parameters', () {
      final id1 = Mark.generateId(
        examId: 'exam_final_2026',
        classId: 'class_tajweed',
        subjectId: 'subj_hadith',
        studentId: 'student_007',
      );

      final id2 = Mark.generateId(
        examId: 'exam_final_2026',
        classId: 'class_tajweed',
        subjectId: 'subj_hadith',
        studentId: 'student_007',
      );

      expect(id1, id2);
    });

    test('instantiates Mark with correct values and default isAbsent = false', () {
      final now = DateTime.now();
      final mark = Mark(
        id: 'mark_001',
        examId: 'exam_1',
        classId: 'class_1',
        subjectId: 'subj_1',
        studentId: 'student_1',
        teacherId: 'teacher_1',
        obtainedMarks: 85.0,
        totalMarks: 100.0,
        createdAt: now,
        updatedAt: now,
      );

      expect(mark.id, 'mark_001');
      expect(mark.isAbsent, isFalse);
      expect(mark.remarks, isNull);
      expect(mark.obtainedMarks, 85.0);
      expect(mark.totalMarks, 100.0);
    });

    test('copyWith updates specified fields and preserves remaining fields', () {
      final now = DateTime.now();
      final mark = Mark(
        id: 'mark_001',
        examId: 'exam_1',
        classId: 'class_1',
        subjectId: 'subj_1',
        studentId: 'student_1',
        teacherId: 'teacher_1',
        obtainedMarks: 85.0,
        totalMarks: 100.0,
        createdAt: now,
        updatedAt: now,
      );

      final updated = mark.copyWith(
        obtainedMarks: 95.0,
        remarks: 'Improved recitation',
        isAbsent: false,
      );

      expect(updated.id, 'mark_001');
      expect(updated.obtainedMarks, 95.0);
      expect(updated.remarks, 'Improved recitation');
      expect(updated.totalMarks, 100.0);
      expect(updated.examId, 'exam_1');
    });
  });

  group('Exam Entity Tests', () {
    test('instantiates Exam with correct values and defaults', () {
      final now = DateTime.now();
      final exam = Exam(
        id: 'exam_midterm_2026',
        nameEn: 'Midterm Examination 2026',
        nameUr: 'ششمائی امتحان 2026',
        nameAr: 'امتحان نصف السنة 2026',
        examType: 'midterm',
        academicYear: '2026-2027',
        startDate: DateTime(2026, 11, 1),
        endDate: DateTime(2026, 11, 15),
        createdAt: now,
      );

      expect(exam.id, 'exam_midterm_2026');
      expect(exam.nameEn, 'Midterm Examination 2026');
      expect(exam.nameUr, 'ششمائی امتحان 2026');
      expect(exam.nameAr, 'امتحان نصف السنة 2026');
      expect(exam.examType, 'midterm');
      expect(exam.academicYear, '2026-2027');
      expect(exam.totalMarks, 100.0);
      expect(exam.passingMarks, 40.0);
      expect(exam.isActive, isTrue);
    });

    test('copyWith updates specified fields and preserves remaining fields', () {
      final now = DateTime.now();
      final exam = Exam(
        id: 'exam_1',
        nameEn: 'First Term',
        nameUr: 'پہلا سہ ماہی',
        nameAr: 'الفصل الأول',
        examType: 'firstTerm',
        academicYear: '2026-2027',
        startDate: DateTime(2026, 9, 1),
        endDate: DateTime(2026, 9, 10),
        createdAt: now,
      );

      final updated = exam.copyWith(
        nameEn: 'First Term Updated',
        totalMarks: 50.0,
        passingMarks: 20.0,
        isActive: false,
      );

      expect(updated.id, 'exam_1');
      expect(updated.nameEn, 'First Term Updated');
      expect(updated.nameUr, 'پہلا سہ ماہی');
      expect(updated.totalMarks, 50.0);
      expect(updated.passingMarks, 20.0);
      expect(updated.isActive, isFalse);
    });
  });
}
