import 'package:flutter/material.dart';
import '../../domain/entities/mark.dart';
import '../../domain/usecases/get_marks_for_class_subject_exam.dart';
import '../../domain/usecases/get_marks_for_student.dart';
import '../../domain/usecases/get_marks_for_class_and_exam.dart';
import '../../domain/usecases/save_marks.dart';

class MarksProvider extends ChangeNotifier {
  final GetMarksForClassSubjectExam _getMarksForClassSubjectExam;
  final GetMarksForStudent _getMarksForStudent;
  final GetMarksForClassAndExam _getMarksForClassAndExam;
  final SaveMarks _saveMarks;

  MarksProvider({
    required GetMarksForClassSubjectExam getMarksForClassSubjectExam,
    required GetMarksForStudent getMarksForStudent,
    required GetMarksForClassAndExam getMarksForClassAndExam,
    required SaveMarks saveMarks,
  })  : _getMarksForClassSubjectExam = getMarksForClassSubjectExam,
        _getMarksForStudent = getMarksForStudent,
        _getMarksForClassAndExam = getMarksForClassAndExam,
        _saveMarks = saveMarks;

  List<Mark> _currentClassSubjectMarks = [];
  List<Mark> get currentClassSubjectMarks => _currentClassSubjectMarks;

  List<Mark> _studentMarks = [];
  List<Mark> get studentMarks => _studentMarks;

  List<Mark> _classExamMarks = [];
  List<Mark> get classExamMarks => _classExamMarks;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String? _error;
  String? get error => _error;

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> fetchMarksForClassSubjectExam({
    required String classId,
    required String subjectId,
    required String examId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentClassSubjectMarks = await _getMarksForClassSubjectExam.execute(
        classId: classId,
        subjectId: subjectId,
        examId: examId,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMarksForStudent(String studentId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _studentMarks = await _getMarksForStudent.execute(studentId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMarksForClassAndExam({
    required String classId,
    required String examId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _classExamMarks = await _getMarksForClassAndExam.execute(
        classId: classId,
        examId: examId,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveMarks(List<Mark> marks) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      await _saveMarks.execute(marks);
      if (marks.isNotEmpty) {
        final sample = marks.first;
        await fetchMarksForClassSubjectExam(
          classId: sample.classId,
          subjectId: sample.subjectId,
          examId: sample.examId,
        );
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
