import 'package:flutter/material.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/features/subjects/domain/entities/subject.dart';
import 'package:madrasa_soffa/features/books/domain/entities/book_progress.dart';
import 'package:madrasa_soffa/features/books/domain/entities/lesson_progress.dart';
import 'package:madrasa_soffa/features/books/domain/repositories/book_progress_repository.dart';
import 'package:madrasa_soffa/features/books/domain/services/book_progress_calculator.dart';
import 'package:madrasa_soffa/models/lesson.dart';

class BookProgressProvider with ChangeNotifier {
  final BookProgressRepository? repository;

  BookProgressProvider({this.repository});

  bool _isLoading = false;
  String? _errorMessage;

  String? _selectedClassId;
  String _selectedSection = 'all';
  String _searchQuery = '';
  bool _filterBehindOnly = false;
  StudentBookProgress? _selectedStudent;

  List<StudentBookProgress> _allStudentProgress = [];
  List<BookOverviewItem> _bookOverviewList = [];
  ClassProgressSummary? _classSummary;
  List<LessonProgress> _firestoreProgress = [];
  List<LessonProgress> _studentProgress = [];

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get selectedClassId => _selectedClassId;
  String get selectedSection => _selectedSection;
  String get searchQuery => _searchQuery;
  bool get filterBehindOnly => _filterBehindOnly;
  StudentBookProgress? get selectedStudent => _selectedStudent;
  List<BookOverviewItem> get bookOverviewList => _bookOverviewList;
  ClassProgressSummary? get classSummary => _classSummary;
  List<LessonProgress> get firestoreProgress => _firestoreProgress;
  List<StudentBookProgress> get allStudentProgress => _allStudentProgress;
  List<LessonProgress> get studentProgress => _studentProgress;

  List<StudentBookProgress> get filteredStudentProgress {
    return _allStudentProgress.where((item) {
      // Section filter
      if (_selectedSection != 'all' &&
          item.section.toLowerCase() != _selectedSection.toLowerCase()) {
        return false;
      }

      // Behind only filter
      if (_filterBehindOnly && !item.isBehind) {
        return false;
      }

      // Search query (name or roll number or father name)
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final nameMatches = item.studentName.toLowerCase().contains(q);
        final rollMatches = item.rollNumber.toLowerCase().contains(q);
        final fatherMatches = item.fatherName.toLowerCase().contains(q);
        if (!nameMatches && !rollMatches && !fatherMatches) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  void selectClassId(String classId) {
    if (_selectedClassId != classId) {
      _selectedClassId = classId;
      _selectedStudent = null;
      notifyListeners();
    }
  }

  void selectSection(String section) {
    _selectedSection = section;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  void toggleFilterBehindOnly(bool value) {
    _filterBehindOnly = value;
    notifyListeners();
  }

  void selectStudent(StudentBookProgress? student) {
    _selectedStudent = student;
    notifyListeners();
  }

  /// Fetches persistent Firestore lesson progress for [classId] and recomputes progress.
  Future<void> fetchClassProgress({
    required String classId,
    required List<Student> students,
    required List<Subject> subjects,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _selectedClassId = classId;
    notifyListeners();

    try {
      if (repository != null) {
        final records = await repository!.getProgressByClass(classId);
        _firestoreProgress = List<LessonProgress>.from(records);
      } else {
        _firestoreProgress = [];
      }

      computeProgress(
        classId: classId,
        students: students,
        subjects: subjects,
        firestoreProgressList: _firestoreProgress,
      );
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Fetches persistent Firestore lesson progress for a specific [classId] and [subjectId]
  /// (required for teachers who only have access to their assigned class + subject combinations).
  Future<void> fetchClassAndSubjectProgress({
    required String classId,
    required String subjectId,
    required List<Student> students,
    required List<Subject> subjects,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _selectedClassId = classId;
    notifyListeners();

    try {
      if (repository != null) {
        final records = await repository!.getProgressByClassAndSubject(
          classId: classId,
          subjectId: subjectId,
        );

        _firestoreProgress = List<LessonProgress>.from(_firestoreProgress);
        _firestoreProgress.removeWhere(
          (p) => p.classId == classId && p.subjectId == subjectId,
        );
        _firestoreProgress.addAll(records);
      }

      computeProgress(
        classId: classId,
        students: students,
        subjects: subjects,
        firestoreProgressList: _firestoreProgress,
      );
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Fetches persistent Firestore lesson progress records for a single student.
  Future<void> fetchProgressForStudent(String studentId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (repository != null) {
        final records = await repository!.getProgressByStudent(studentId);
        _studentProgress = List<LessonProgress>.from(records);
      } else {
        _studentProgress = [];
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Recalculates book progress based on available enrolled students, active subjects,
  /// and underlying Firestore (or legacy SQLite) lesson tracking records.
  void computeProgress({
    required String classId,
    required List<Student> students,
    required List<Subject> subjects,
    List<Lesson>? legacyLessons,
    List<LessonProgress>? firestoreProgressList,
  }) {
    _isLoading = true;
    _errorMessage = null;
    _selectedClassId = classId;

    try {
      final activeProgressList = firestoreProgressList ?? _firestoreProgress;

      final enrolledStudents = students
          .where((s) => s.classId == classId && s.isActive)
          .toList();

      final activeSubjects = subjects.where((s) => s.isActive).toList();

      List<StudentBookProgress> computedStudentProgress = [];
      Map<String, List<double>> subjectProgressMap = {};
      Map<String, int> subjectBehindCountMap = {};
      Map<String, int> subjectTotalLessonsMap = {};
      Map<String, int> subjectCompletedLessonsMap = {};

      for (var sub in activeSubjects) {
        subjectProgressMap[sub.id] = [];
        subjectBehindCountMap[sub.id] = 0;
        subjectTotalLessonsMap[sub.id] = 0;
        subjectCompletedLessonsMap[sub.id] = 0;
      }

      int totalBehindStudents = 0;

      for (var student in enrolledStudents) {
        List<StudentSubjectProgress> subProgresses = [];
        List<double> studentSubjectPercentages = [];
        int totalStudentLessons = 0;
        int totalStudentCompleted = 0;
        bool studentIsBehind = false;

        for (var subject in activeSubjects) {
          // 1. Check for Firestore progress (uses string studentId and subjectId)
          LessonProgress? matchedFirestore;
          if (activeProgressList.isNotEmpty) {
            for (var p in activeProgressList) {
              if (p.studentId == student.id && p.subjectId == subject.id) {
                matchedFirestore = p;
                break;
              }
            }
          }

          if (matchedFirestore != null) {
            final completed = matchedFirestore.completedLessons;
            final total = matchedFirestore.totalLessons;
            final progressPct = BookProgressCalculator.calculateProgressPercentage(
              completed,
              total,
            );
            final remaining = BookProgressCalculator.calculateRemainingLessons(
              completed,
              total,
            );
            final isBehind = BookProgressCalculator.isBehind(progressPct);

            if (isBehind) {
              studentIsBehind = true;
              subjectBehindCountMap[subject.id] =
                  (subjectBehindCountMap[subject.id] ?? 0) + 1;
            }

            subProgresses.add(
              StudentSubjectProgress(
                subjectId: subject.id,
                subjectNameEn: subject.nameEn,
                subjectNameUr: subject.nameUr,
                subjectNameAr: subject.nameAr,
                totalLessons: total,
                completedLessons: completed,
                remainingLessons: remaining,
                progressPercentage: progressPct,
                hasTrackedLessons: true,
              ),
            );

            totalStudentCompleted += completed;
            totalStudentLessons += total;
            studentSubjectPercentages.add(progressPct);
            subjectProgressMap[subject.id]?.add(progressPct);
            subjectTotalLessonsMap[subject.id] =
                (subjectTotalLessonsMap[subject.id] ?? 0) + total;
            subjectCompletedLessonsMap[subject.id] =
                (subjectCompletedLessonsMap[subject.id] ?? 0) + completed;
          } else {
            // 2. Check for legacy SQLite lesson tracking (backward compatibility)
            Lesson? matchedLegacy;
            if (legacyLessons != null && legacyLessons.isNotEmpty) {
              final parsedStudentId = int.tryParse(student.id);
              for (var l in legacyLessons) {
                final subMatch =
                    l.subject.toLowerCase() == subject.nameEn.toLowerCase() ||
                        l.subject.toLowerCase() == subject.nameUr.toLowerCase() ||
                        l.subject.toLowerCase() == subject.nameAr.toLowerCase();
                if (parsedStudentId != null &&
                    l.studentId == parsedStudentId &&
                    subMatch) {
                  matchedLegacy = l;
                  break;
                }
              }
            }

            if (matchedLegacy != null) {
              final progress = matchedLegacy.progress.clamp(0.0, 100.0);
              final isBehind = BookProgressCalculator.isBehind(progress);
              if (isBehind) {
                studentIsBehind = true;
                subjectBehindCountMap[subject.id] =
                    (subjectBehindCountMap[subject.id] ?? 0) + 1;
              }

              subProgresses.add(
                StudentSubjectProgress(
                  subjectId: subject.id,
                  subjectNameEn: subject.nameEn,
                  subjectNameUr: subject.nameUr,
                  subjectNameAr: subject.nameAr,
                  totalLessons: 100, // Legacy progress percentage representation
                  completedLessons: progress.toInt(),
                  remainingLessons: (100 - progress.toInt()).clamp(0, 100),
                  progressPercentage: progress,
                  hasTrackedLessons: true,
                ),
              );

              totalStudentCompleted += progress.toInt();
              totalStudentLessons += 100;
              studentSubjectPercentages.add(progress);
              subjectProgressMap[subject.id]?.add(progress);
            } else {
              // 3. No tracked lessons yet for this student & subject (do not fabricate)
              subProgresses.add(
                StudentSubjectProgress(
                  subjectId: subject.id,
                  subjectNameEn: subject.nameEn,
                  subjectNameUr: subject.nameUr,
                  subjectNameAr: subject.nameAr,
                  totalLessons: 0,
                  completedLessons: 0,
                  remainingLessons: 0,
                  progressPercentage: 0.0,
                  hasTrackedLessons: false,
                ),
              );
              studentSubjectPercentages.add(0.0);
              subjectProgressMap[subject.id]?.add(0.0);
            }
          }
        }

        final overallPercent =
            BookProgressCalculator.calculateAverage(studentSubjectPercentages);

        if (studentIsBehind) {
          totalBehindStudents++;
        }

        computedStudentProgress.add(
          StudentBookProgress(
            studentId: student.id,
            studentName: student.name,
            fatherName: student.fatherName,
            rollNumber: student.rollNumber,
            classId: student.classId,
            section: 'A',
            subjectProgresses: subProgresses,
            overallProgressPercentage: overallPercent,
            totalCompletedLessons: totalStudentCompleted,
            totalLessons: totalStudentLessons,
            isBehind: studentIsBehind,
          ),
        );
      }

      // Build book overview items
      List<BookOverviewItem> overviewItems = [];
      for (var subject in activeSubjects) {
        final percentages = subjectProgressMap[subject.id] ?? [];
        final avgPercent = BookProgressCalculator.calculateAverage(percentages);
        final behindCount = subjectBehindCountMap[subject.id] ?? 0;
        final totLessons = subjectTotalLessonsMap[subject.id] ?? 0;
        final compLessons = subjectCompletedLessonsMap[subject.id] ?? 0;

        overviewItems.add(
          BookOverviewItem(
            subjectId: subject.id,
            nameEn: subject.nameEn,
            nameUr: subject.nameUr,
            nameAr: subject.nameAr,
            totalLessons: totLessons,
            completedLessons: compLessons,
            remainingLessons: BookProgressCalculator.calculateRemainingLessons(
              compLessons,
              totLessons,
            ),
            averageProgressPercentage: avgPercent,
            studentsBehindCount: behindCount,
            totalStudents: enrolledStudents.length,
          ),
        );
      }

      // Build class summary
      final allStudentPercentages =
          computedStudentProgress.map((s) => s.overallProgressPercentage).toList();
      final classAvgProgress =
          BookProgressCalculator.calculateAverage(allStudentPercentages);

      _classSummary = ClassProgressSummary(
        classId: classId,
        totalStudents: enrolledStudents.length,
        totalBooks: activeSubjects.length,
        averageProgress: classAvgProgress,
        studentsBehindCount: totalBehindStudents,
        studentsOnTrackCount: enrolledStudents.length - totalBehindStudents,
      );

      _allStudentProgress = computedStudentProgress;
      _bookOverviewList = overviewItems;

      // Preserve selected student if updated
      if (_selectedStudent != null) {
        _selectedStudent = computedStudentProgress.firstWhere(
          (s) => s.studentId == _selectedStudent!.studentId,
          orElse: () => _selectedStudent!,
        );
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Saves or updates a lesson progress record to Firestore.
  Future<bool> saveProgress(LessonProgress progress) async {
    if (repository == null) return false;
    try {
      await repository!.saveProgress(progress);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Updates a student's lesson progress and saves to Firestore via [repository].
  Future<bool> updateStudentProgress({
    required String classId,
    required String subjectId,
    required String studentId,
    required int completedLessons,
    required int totalLessons,
    required String teacherId,
    List<Student>? students,
    List<Subject>? subjects,
  }) async {
    if (repository == null) {
      _errorMessage = 'Repository not configured';
      notifyListeners();
      return false;
    }

    try {
      final docId = LessonProgress.buildId(
        classId: classId,
        subjectId: subjectId,
        studentId: studentId,
      );

      final progress = LessonProgress(
        id: docId,
        studentId: studentId,
        subjectId: subjectId,
        classId: classId,
        completedLessons: completedLessons,
        totalLessons: totalLessons,
        updatedBy: teacherId,
        updatedAt: DateTime.now(),
      );

      await repository!.saveProgress(progress);

      // Update in-memory firestoreProgress list
      _firestoreProgress = List<LessonProgress>.from(_firestoreProgress);
      final index = _firestoreProgress.indexWhere((p) => p.id == docId);
      if (index >= 0) {
        _firestoreProgress[index] = progress;
      } else {
        _firestoreProgress.add(progress);
      }

      // Recompute if student & subject lists are available
      if (students != null && subjects != null) {
        computeProgress(
          classId: classId,
          students: students,
          subjects: subjects,
          firestoreProgressList: _firestoreProgress,
        );
      } else {
        notifyListeners();
      }

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
