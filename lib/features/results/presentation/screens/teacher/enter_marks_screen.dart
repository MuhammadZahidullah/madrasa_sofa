import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import '../../../../classes/domain/entities/madrasa_class.dart';
import '../../../../subjects/domain/entities/subject.dart';
import '../../../../students/domain/entities/student.dart';
import '../../../../students/presentation/providers/student_provider.dart';
import '../../../domain/entities/exam.dart';
import '../../../domain/entities/mark.dart';
import '../../../domain/services/marks_calculator.dart';
import '../../providers/exam_provider.dart';
import '../../providers/marks_provider.dart';

class EnterMarksScreen extends StatefulWidget {
  final MadrasaClass madrasaClass;
  final Subject subject;
  final String teacherId;

  const EnterMarksScreen({
    super.key,
    required this.madrasaClass,
    required this.subject,
    required this.teacherId,
  });

  @override
  State<EnterMarksScreen> createState() => _EnterMarksScreenState();
}

class _StudentMarkRowState {
  final Student student;
  final TextEditingController marksController;
  final TextEditingController remarksController;
  bool isAbsent;
  MarkEvaluation? evaluation;
  DateTime? originalCreatedAt;

  _StudentMarkRowState({
    required this.student,
    required this.marksController,
    required this.remarksController,
    this.isAbsent = false,
    this.originalCreatedAt,
  });

  void dispose() {
    marksController.dispose();
    remarksController.dispose();
  }
}

class _EnterMarksScreenState extends State<EnterMarksScreen> {
  Exam? _selectedExam;
  final List<_StudentMarkRowState> _rowStates = [];
  bool _isLoadingInitial = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final examProvider = Provider.of<ExamProvider>(context, listen: false);
      if (examProvider.exams.isEmpty) {
        await examProvider.fetchExams();
      }

      final activeExams = examProvider.activeExams;
      if (activeExams.isNotEmpty) {
        setState(() {
          _selectedExam = activeExams.first;
        });
        await _loadStudentsAndMarks();
      } else {
        setState(() {
          _isLoadingInitial = false;
        });
      }
    });
  }

  @override
  void dispose() {
    for (final row in _rowStates) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _loadStudentsAndMarks() async {
    if (_selectedExam == null) return;

    setState(() => _isLoadingInitial = true);

    final studentProvider = Provider.of<StudentProvider>(context, listen: false);
    final marksProvider = Provider.of<MarksProvider>(context, listen: false);

    await studentProvider.fetchStudentsByClassId(widget.madrasaClass.id);
    await marksProvider.fetchMarksForClassSubjectExam(
      classId: widget.madrasaClass.id,
      subjectId: widget.subject.id,
      examId: _selectedExam!.id,
    );

    for (final row in _rowStates) {
      row.dispose();
    }
    _rowStates.clear();

    final students = studentProvider.students;
    final existingMarks = marksProvider.currentClassSubjectMarks;
    final markMap = {for (final m in existingMarks) m.studentId: m};

    final exam = _selectedExam!;

    for (final student in students) {
      final existingMark = markMap[student.id];
      final isAbsent = existingMark?.isAbsent ?? false;
      final marksText = existingMark != null && !isAbsent
          ? (existingMark.obtainedMarks % 1 == 0
              ? existingMark.obtainedMarks.toInt().toString()
              : existingMark.obtainedMarks.toString())
          : '';

      final remarksText = existingMark?.remarks ?? '';

      final row = _StudentMarkRowState(
        student: student,
        marksController: TextEditingController(text: marksText),
        remarksController: TextEditingController(text: remarksText),
        isAbsent: isAbsent,
        originalCreatedAt: existingMark?.createdAt,
      );

      _updateEvaluation(row, exam);
      _rowStates.add(row);
    }

    setState(() => _isLoadingInitial = false);
  }

  void _updateEvaluation(_StudentMarkRowState row, Exam exam) {
    if (row.isAbsent) {
      row.evaluation = MarksCalculator.evaluate(
        obtainedMarks: 0,
        totalMarks: exam.totalMarks,
        passingMarks: exam.passingMarks,
        isAbsent: true,
      );
      return;
    }

    final val = double.tryParse(row.marksController.text.trim());
    if (val != null && MarksCalculator.isValid(obtainedMarks: val, totalMarks: exam.totalMarks)) {
      row.evaluation = MarksCalculator.evaluate(
        obtainedMarks: val,
        totalMarks: exam.totalMarks,
        passingMarks: exam.passingMarks,
        isAbsent: false,
      );
    } else {
      row.evaluation = null;
    }
  }

  String _getLocalizedTitle(BuildContext context, Exam exam) {
    final languageCode = Localizations.localeOf(context).languageCode;
    switch (languageCode) {
      case 'ur':
        return exam.titleUr.trim().isNotEmpty ? exam.titleUr : exam.titleEn;
      case 'ar':
        return exam.titleAr.trim().isNotEmpty ? exam.titleAr : exam.titleEn;
      case 'en':
      default:
        return exam.titleEn.trim().isNotEmpty
            ? exam.titleEn
            : (exam.titleUr.trim().isNotEmpty ? exam.titleUr : exam.titleAr);
    }
  }

  String _getLocalizedSubjectName(BuildContext context, Subject subject) {
    final languageCode = Localizations.localeOf(context).languageCode;
    switch (languageCode) {
      case 'ur':
        return subject.nameUr.trim().isNotEmpty ? subject.nameUr : subject.nameEn;
      case 'ar':
        return subject.nameAr.trim().isNotEmpty ? subject.nameAr : subject.nameEn;
      case 'en':
      default:
        return subject.nameEn.trim().isNotEmpty
            ? subject.nameEn
            : (subject.nameUr.trim().isNotEmpty ? subject.nameUr : subject.nameAr);
    }
  }

  String _getLocalizedClassName(BuildContext context, MadrasaClass cls) {
    final languageCode = Localizations.localeOf(context).languageCode;
    switch (languageCode) {
      case 'ur':
        return cls.nameUr.trim().isNotEmpty ? cls.nameUr : cls.nameEn;
      case 'ar':
        return cls.nameAr.trim().isNotEmpty ? cls.nameAr : cls.nameEn;
      case 'en':
      default:
        return cls.nameEn.trim().isNotEmpty
            ? cls.nameEn
            : (cls.nameUr.trim().isNotEmpty ? cls.nameUr : cls.nameAr);
    }
  }

  Future<void> _saveAllMarks() async {
    if (_selectedExam == null) return;
    final exam = _selectedExam!;
    final l10n = AppLocalizations.of(context)!;

    // Validate entries
    for (final row in _rowStates) {
      if (row.isAbsent) continue;
      final text = row.marksController.text.trim();
      if (text.isEmpty) continue; // Optional: skip un-entered or validate if required

      final score = double.tryParse(text);
      if (score == null || !MarksCalculator.isValid(obtainedMarks: score, totalMarks: exam.totalMarks)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${row.student.name}: ${l10n.invalidMarksError} (Max: ${exam.totalMarks.toStringAsFixed(0)})',
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }
    }

    final marksToSave = <Mark>[];
    final now = DateTime.now();

    for (final row in _rowStates) {
      final text = row.marksController.text.trim();
      if (!row.isAbsent && text.isEmpty) {
        continue; // Only save entered marks or marked absent
      }

      final score = row.isAbsent ? 0.0 : (double.tryParse(text) ?? 0.0);

      final deterministicId = Mark.generateId(
        examId: exam.id,
        classId: widget.madrasaClass.id,
        subjectId: widget.subject.id,
        studentId: row.student.id,
      );

      marksToSave.add(
        Mark(
          id: deterministicId,
          examId: exam.id,
          classId: widget.madrasaClass.id,
          subjectId: widget.subject.id,
          studentId: row.student.id,
          teacherId: widget.teacherId,
          obtainedMarks: score,
          totalMarks: exam.totalMarks,
          isAbsent: row.isAbsent,
          remarks: row.remarksController.text.trim().isNotEmpty
              ? row.remarksController.text.trim()
              : null,
          createdAt: row.originalCreatedAt ?? now,
          updatedAt: now,
        ),
      );
    }

    if (marksToSave.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.markAtLeastOneStudent)),
      );
      return;
    }

    final marksProvider = Provider.of<MarksProvider>(context, listen: false);
    final success = await marksProvider.saveMarks(marksToSave);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.marksSavedSuccess),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(marksProvider.error ?? 'Failed to save marks'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final examProvider = Provider.of<ExamProvider>(context);
    final activeExams = examProvider.activeExams;
    final marksProvider = Provider.of<MarksProvider>(context);

    final className = _getLocalizedClassName(context, widget.madrasaClass);
    final subjectName = _getLocalizedSubjectName(context, widget.subject);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.enterMarks),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Header card with Class, Subject, and Exam selector
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            className,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subjectName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (activeExams.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.shade300),
                    ),
                    child: Text(
                      l10n.noExamsAvailable,
                      style: TextStyle(color: Colors.amber.shade900),
                    ),
                  )
                else
                  DropdownButtonFormField<Exam>(
                    isExpanded: true,
                    initialValue: _selectedExam != null &&
                            activeExams.any((e) => e.id == _selectedExam!.id)
                        ? activeExams.firstWhere((e) => e.id == _selectedExam!.id)
                        : activeExams.first,
                    decoration: InputDecoration(
                      labelText: l10n.selectExam,
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    selectedItemBuilder: (context) {
                      return activeExams.map((exam) {
                        final title = _getLocalizedTitle(context, exam);
                        return Text(
                          '$title (${exam.academicYear}) - ${l10n.totalMarks}: ${exam.totalMarks.toStringAsFixed(0)}',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        );
                      }).toList();
                    },
                    items: activeExams.map((exam) {
                      final title = _getLocalizedTitle(context, exam);
                      return DropdownMenuItem<Exam>(
                        value: exam,
                        child: Text(
                          '$title (${exam.academicYear}) - ${l10n.totalMarks}: ${exam.totalMarks.toStringAsFixed(0)}',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      );
                    }).toList(),
                    onChanged: (exam) {
                      if (exam != null) {
                        setState(() {
                          _selectedExam = exam;
                        });
                        _loadStudentsAndMarks();
                      }
                    },
                  ),
              ],
            ),
          ),

          // Students list
          Expanded(
            child: _isLoadingInitial
                ? const Center(child: CircularProgressIndicator())
                : _rowStates.isEmpty
                    ? Center(
                        child: Text(
                          l10n.noStudentsInClass,
                          style: const TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: _rowStates.length,
                        itemBuilder: (context, index) {
                          final row = _rowStates[index];
                          final exam = _selectedExam;

                          return Card(
                            elevation: 1.5,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                                        child: Padding(
                                          padding: const EdgeInsets.all(4.0),
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              row.student.rollNumber.isNotEmpty
                                                  ? row.student.rollNumber
                                                  : '${index + 1}',
                                              style: TextStyle(
                                                color: AppTheme.primaryColor,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              row.student.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            if (row.student.fatherName.isNotEmpty)
                                              Text(
                                                row.student.fatherName,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        fit: FlexFit.loose,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                l10n.markAbsent,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: row.isAbsent
                                                      ? Colors.red
                                                      : Colors.grey.shade700,
                                                  fontWeight: row.isAbsent
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                ),
                                              ),
                                            ),
                                            Checkbox(
                                              value: row.isAbsent,
                                              activeColor: Colors.red,
                                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              visualDensity: VisualDensity.compact,
                                              onChanged: (val) {
                                                setState(() {
                                                  row.isAbsent = val ?? false;
                                                  if (row.isAbsent) {
                                                    row.marksController.clear();
                                                  }
                                                  if (exam != null) {
                                                    _updateEvaluation(row, exam);
                                                  }
                                                });
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: TextField(
                                          controller: row.marksController,
                                          enabled: !row.isAbsent,
                                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                          decoration: InputDecoration(
                                            isDense: true,
                                            labelText: l10n.obtainedMarks,
                                            hintText: exam != null
                                                ? '0 - ${exam.totalMarks.toStringAsFixed(0)}'
                                                : '',
                                            border: const OutlineInputBorder(),
                                            contentPadding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 10,
                                            ),
                                          ),
                                          onChanged: (_) {
                                            setState(() {
                                              if (exam != null) {
                                                _updateEvaluation(row, exam);
                                              }
                                            });
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        flex: 3,
                                        child: TextField(
                                          controller: row.remarksController,
                                          decoration: InputDecoration(
                                            isDense: true,
                                            labelText: l10n.marksRemarks,
                                            border: const OutlineInputBorder(),
                                            contentPadding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 10,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (row.evaluation != null) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Flexible(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: row.isAbsent
                                                  ? Colors.orange.shade100
                                                  : (row.evaluation!.isPassed
                                                      ? Colors.green.shade100
                                                      : Colors.red.shade100),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              row.isAbsent
                                                  ? l10n.markAbsent
                                                  : '${l10n.grade}: ${row.evaluation!.grade} (${row.evaluation!.percentage.toStringAsFixed(1)}%) - ${row.evaluation!.isPassed ? l10n.passed : l10n.failed}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: row.isAbsent
                                                    ? Colors.orange.shade900
                                                    : (row.evaluation!.isPassed
                                                        ? Colors.green.shade900
                                                        : Colors.red.shade900),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),

          // Bottom Save Button
          if (_rowStates.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: marksProvider.isSaving ? null : _saveAllMarks,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: marksProvider.isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          l10n.saveMarks,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
