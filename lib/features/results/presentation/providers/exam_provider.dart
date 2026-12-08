import 'package:flutter/material.dart';
import '../../domain/entities/exam.dart';
import '../../domain/usecases/get_exams.dart';
import '../../domain/usecases/add_exam.dart';
import '../../domain/usecases/update_exam.dart';
import '../../domain/usecases/delete_exam.dart';

class ExamProvider extends ChangeNotifier {
  final GetExams _getExams;
  final AddExam _addExam;
  final UpdateExam _updateExam;
  final DeleteExam _deleteExam;

  ExamProvider({
    required GetExams getExams,
    required AddExam addExam,
    required UpdateExam updateExam,
    required DeleteExam deleteExam,
  })  : _getExams = getExams,
        _addExam = addExam,
        _updateExam = updateExam,
        _deleteExam = deleteExam;

  List<Exam> _exams = [];
  List<Exam> get exams => _exams;

  List<Exam> get activeExams => _exams.where((e) => e.isActive).toList();

  Exam? getExamById(String id) {
    try {
      return _exams.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> fetchExams({bool onlyActive = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _exams = await _getExams.execute(onlyActive: onlyActive);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addExam(Exam exam) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _addExam.execute(exam);
      await fetchExams();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateExam(Exam exam) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _updateExam.execute(exam);
      final index = _exams.indexWhere((e) => e.id == exam.id);
      if (index != -1) {
        final list = List<Exam>.from(_exams);
        list[index] = exam;
        _exams = list;
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteExam(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _deleteExam.execute(id);
      _exams.removeWhere((e) => e.id == id);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
