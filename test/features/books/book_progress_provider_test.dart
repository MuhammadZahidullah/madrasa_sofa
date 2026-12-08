import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/books/presentation/providers/book_progress_provider.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/features/subjects/domain/entities/subject.dart';
import 'package:madrasa_soffa/models/lesson.dart';

void main() {
  group('BookProgressProvider Tests', () {
    late BookProgressProvider provider;

    final dummyStudents = [
      Student(
        id: '1',
        name: 'Zaid Khan',
        fatherName: 'Tariq Khan',
        classId: 'class_1',
        rollNumber: '101',
        isActive: true,
        createdAt: DateTime.now(),
      ),
      Student(
        id: '2',
        name: 'Bilal Ahmed',
        fatherName: 'Ahmed Ali',
        classId: 'class_1',
        rollNumber: '102',
        isActive: true,
        createdAt: DateTime.now(),
      ),
      Student(
        id: '3',
        name: 'Usman Ghani',
        fatherName: 'Farooq Ghani',
        classId: 'class_2',
        rollNumber: '201',
        isActive: true,
        createdAt: DateTime.now(),
      ),
    ];

    final dummySubjects = [
      Subject(
        id: 'sub_1',
        nameEn: 'Tajweed',
        nameUr: 'تجوید',
        nameAr: 'تجويد',
        isActive: true,
        createdAt: DateTime.now(),
      ),
      Subject(
        id: 'sub_2',
        nameEn: 'Fiqh',
        nameUr: 'فقہ',
        nameAr: 'فقه',
        isActive: true,
        createdAt: DateTime.now(),
      ),
    ];

    setUp(() {
      provider = BookProgressProvider();
    });

    test('Initial state is correct', () {
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.selectedClassId, isNull);
      expect(provider.selectedSection, 'all');
      expect(provider.searchQuery, '');
      expect(provider.filterBehindOnly, isFalse);
      expect(provider.filteredStudentProgress, isEmpty);
      expect(provider.bookOverviewList, isEmpty);
      expect(provider.classSummary, isNull);
    });

    test('computeProgress handles untracked lessons safely without division by zero', () {
      provider.computeProgress(
        classId: 'class_1',
        students: dummyStudents,
        subjects: dummySubjects,
      );

      expect(provider.selectedClassId, 'class_1');
      expect(provider.classSummary, isNotNull);
      expect(provider.classSummary!.totalStudents, 2);
      expect(provider.classSummary!.totalBooks, 2);
      expect(provider.classSummary!.averageProgress, 0.0);
      expect(provider.classSummary!.studentsBehindCount, 0);

      expect(provider.filteredStudentProgress.length, 2);
      final firstStudent = provider.filteredStudentProgress.first;
      expect(firstStudent.studentName, 'Zaid Khan');
      expect(firstStudent.overallProgressPercentage, 0.0);
      expect(firstStudent.subjectProgresses.first.hasTrackedLessons, isFalse);
      expect(firstStudent.subjectProgresses.first.totalLessons, 0);
      expect(firstStudent.subjectProgresses.first.progressPercentage, 0.0);
    });

    test('computeProgress with underlying legacy lessons computes accurately', () {
      final legacyLessons = [
        Lesson(
          id: 1,
          studentId: 1,
          subject: 'Tajweed',
          progress: 80.0,
        ),
        Lesson(
          id: 2,
          studentId: 2,
          subject: 'Tajweed',
          progress: 30.0, // Behind (< 50%)
        ),
      ];

      provider.computeProgress(
        classId: 'class_1',
        students: dummyStudents,
        subjects: dummySubjects,
        legacyLessons: legacyLessons,
      );

      expect(provider.filteredStudentProgress.length, 2);

      final student1 = provider.filteredStudentProgress.firstWhere((s) => s.studentId == '1');
      expect(student1.isBehind, isFalse);
      final student1Tajweed = student1.subjectProgresses.firstWhere((s) => s.subjectId == 'sub_1');
      expect(student1Tajweed.hasTrackedLessons, isTrue);
      expect(student1Tajweed.progressPercentage, 80.0);

      final student2 = provider.filteredStudentProgress.firstWhere((s) => s.studentId == '2');
      expect(student2.isBehind, isTrue);
      final student2Tajweed = student2.subjectProgresses.firstWhere((s) => s.subjectId == 'sub_1');
      expect(student2Tajweed.hasTrackedLessons, isTrue);
      expect(student2Tajweed.progressPercentage, 30.0);

      expect(provider.classSummary!.studentsBehindCount, 1);
    });

    test('Search filter by name and roll number works correctly', () {
      provider.computeProgress(
        classId: 'class_1',
        students: dummyStudents,
        subjects: dummySubjects,
      );

      provider.setSearchQuery('Zaid');
      expect(provider.filteredStudentProgress.length, 1);
      expect(provider.filteredStudentProgress.first.studentName, 'Zaid Khan');

      provider.setSearchQuery('102');
      expect(provider.filteredStudentProgress.length, 1);
      expect(provider.filteredStudentProgress.first.studentName, 'Bilal Ahmed');

      provider.setSearchQuery('NonExistent');
      expect(provider.filteredStudentProgress, isEmpty);

      provider.setSearchQuery('');
      expect(provider.filteredStudentProgress.length, 2);
    });

    test('Filter behind only works as expected', () {
      final legacyLessons = [
        Lesson(id: 1, studentId: 1, subject: 'Tajweed', progress: 90.0),
        Lesson(id: 2, studentId: 2, subject: 'Tajweed', progress: 20.0),
      ];

      provider.computeProgress(
        classId: 'class_1',
        students: dummyStudents,
        subjects: dummySubjects,
        legacyLessons: legacyLessons,
      );

      provider.toggleFilterBehindOnly(true);
      expect(provider.filteredStudentProgress.length, 1);
      expect(provider.filteredStudentProgress.first.studentName, 'Bilal Ahmed');

      provider.toggleFilterBehindOnly(false);
      expect(provider.filteredStudentProgress.length, 2);
    });

    test('selectSection works as expected', () {
      provider.computeProgress(
        classId: 'class_1',
        students: dummyStudents,
        subjects: dummySubjects,
      );

      provider.selectSection('A');
      expect(provider.filteredStudentProgress.length, 2);

      provider.selectSection('B');
      expect(provider.filteredStudentProgress.length, 0);

      provider.selectSection('all');
      expect(provider.filteredStudentProgress.length, 2);
    });
  });
}
