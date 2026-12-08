import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import '../../../../auth/presentation/providers/auth_provider.dart';
import '../../../../subjects/presentation/providers/subject_provider.dart';
import '../../../../subjects/domain/entities/subject.dart';
import '../../../domain/entities/exam.dart';
import '../../../domain/entities/mark.dart';
import '../../../domain/services/marks_calculator.dart';
import '../../providers/exam_provider.dart';
import '../../providers/marks_provider.dart';

class StudentResultsScreen extends StatefulWidget {
  const StudentResultsScreen({super.key});

  @override
  State<StudentResultsScreen> createState() => _StudentResultsScreenState();
}

class _StudentResultsScreenState extends State<StudentResultsScreen> {
  String? _selectedExamId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final studentId = authProvider.appUser?.studentId;

      final examProvider = Provider.of<ExamProvider>(context, listen: false);
      final subjectProvider = Provider.of<SubjectProvider>(context, listen: false);
      final marksProvider = Provider.of<MarksProvider>(context, listen: false);

      await Future.wait([
        examProvider.fetchExams(),
        subjectProvider.fetchSubjects(),
        if (studentId != null && studentId.isNotEmpty)
          marksProvider.fetchMarksForStudent(studentId),
      ]);
    });
  }

  String _getLocalizedExamTitle(BuildContext context, Exam exam) {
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final studentId = authProvider.appUser?.studentId;

    if (studentId == null || studentId.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.myResults),
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              l10n.accountNotConfigured,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myResults),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer3<MarksProvider, ExamProvider, SubjectProvider>(
        builder: (context, marksProvider, examProvider, subjectProvider, _) {
          if (marksProvider.isLoading || examProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (marksProvider.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  marksProvider.error!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final studentMarks = marksProvider.studentMarks;
          if (studentMarks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.school_outlined,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noMarksRecorded,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            );
          }

          // Group marks by examId
          final examGroups = <String, List<Mark>>{};
          for (final mark in studentMarks) {
            examGroups.putIfAbsent(mark.examId, () => []).add(mark);
          }

          final examIds = examGroups.keys.toList();
          if (_selectedExamId == null || !examIds.contains(_selectedExamId)) {
            _selectedExamId = examIds.first;
          }

          final currentMarks = examGroups[_selectedExamId] ?? [];

          // Find current exam entity
          Exam? currentExam;
          try {
            currentExam = examProvider.exams.firstWhere((e) => e.id == _selectedExamId);
          } catch (_) {
            currentExam = null;
          }

          // Calculate overall stats for the selected exam
          double totalObtained = 0.0;
          double totalPossible = 0.0;
          int totalSubjects = currentMarks.length;
          int passedSubjects = 0;

          for (final mark in currentMarks) {
            final effectiveTotal = mark.totalMarks > 0
                ? mark.totalMarks
                : (currentExam?.totalMarks ?? 100.0);
            totalPossible += effectiveTotal;

            if (!mark.isAbsent) {
              totalObtained += mark.obtainedMarks;
            }

            final isPassed = MarksCalculator.isPassing(
              obtainedMarks: mark.obtainedMarks,
              totalMarks: effectiveTotal,
              passingMarks: currentExam?.passingMarks,
              isAbsent: mark.isAbsent,
            );
            if (isPassed) passedSubjects++;
          }

          final overallPercentage = totalPossible > 0
              ? double.parse(((totalObtained / totalPossible) * 100.0).toStringAsFixed(2))
              : 0.0;

          final overallGrade = totalPossible > 0
              ? MarksCalculator.calculateGrade(
                  obtainedMarks: totalObtained,
                  totalMarks: totalPossible,
                  passingMarks: (totalPossible * 0.40),
                )
              : '-';

          final isOverallPassed = passedSubjects == totalSubjects && totalSubjects > 0;

          return RefreshIndicator(
            onRefresh: () async {
              await marksProvider.fetchMarksForStudent(studentId);
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Exam Selector
                  if (examIds.length > 1) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedExamId,
                          isExpanded: true,
                          items: examIds.map((id) {
                            Exam? exam;
                            try {
                              exam = examProvider.exams.firstWhere((e) => e.id == id);
                            } catch (_) {
                              exam = null;
                            }
                            final title = exam != null
                                ? _getLocalizedExamTitle(context, exam)
                                : id;
                            final year = exam?.academicYear ?? '';
                            return DropdownMenuItem(
                              value: id,
                              child: Text(
                                year.isNotEmpty ? '$title ($year)' : title,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedExamId = val;
                              });
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Overall Summary Card
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    color: AppTheme.primaryColor,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          if (currentExam != null)
                            Text(
                              _getLocalizedExamTitle(context, currentExam),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildSummaryItem(
                                  label: l10n.obtainedMarks,
                                  value: '${totalObtained.toStringAsFixed(0)} / ${totalPossible.toStringAsFixed(0)}',
                                ),
                              ),
                              Expanded(
                                child: _buildSummaryItem(
                                  label: l10n.percentage,
                                  value: '$overallPercentage%',
                                ),
                              ),
                              Expanded(
                                child: _buildSummaryItem(
                                  label: l10n.grade,
                                  value: overallGrade,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isOverallPassed
                                  ? Colors.green.shade600
                                  : Colors.red.shade600,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isOverallPassed ? l10n.passed : l10n.failed,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  Text(
                    l10n.results,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),

                  // List of Subject Marks Cards
                  ...currentMarks.map((mark) {
                    Subject? subject;
                    try {
                      subject = subjectProvider.subjects.firstWhere((s) => s.id == mark.subjectId);
                    } catch (_) {
                      subject = null;
                    }

                    final subjectTitle = subject != null
                        ? _getLocalizedSubjectName(context, subject)
                        : mark.subjectId;

                    final effectiveTotal = mark.totalMarks > 0
                        ? mark.totalMarks
                        : (currentExam?.totalMarks ?? 100.0);

                    final eval = MarksCalculator.evaluate(
                      obtainedMarks: mark.obtainedMarks,
                      totalMarks: effectiveTotal,
                      passingMarks: currentExam?.passingMarks,
                      isAbsent: mark.isAbsent,
                    );

                    return Card(
                      elevation: 1.5,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    subjectTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: eval.isAbsent
                                        ? Colors.orange.shade100
                                        : (eval.isPassed
                                            ? Colors.green.shade100
                                            : Colors.red.shade100),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    eval.isAbsent
                                        ? l10n.markAbsent
                                        : (eval.isPassed ? l10n.passed : l10n.failed),
                                    style: TextStyle(
                                      color: eval.isAbsent
                                          ? Colors.orange.shade900
                                          : (eval.isPassed
                                              ? Colors.green.shade900
                                              : Colors.red.shade900),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 10,
                                horizontal: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? Colors.black.withValues(alpha: 0.2)
                                    : Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Theme.of(context).brightness == Brightness.dark
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : Colors.grey.shade200,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _buildSubjectStatItem(
                                      context,
                                      label: l10n.obtainedMarks,
                                      value: eval.isAbsent
                                          ? l10n.markAbsent
                                          : '${mark.obtainedMarks.toStringAsFixed(0)} / ${effectiveTotal.toStringAsFixed(0)}',
                                    ),
                                  ),
                                  Container(
                                    height: 26,
                                    width: 1,
                                    color: Theme.of(context).brightness == Brightness.dark
                                        ? Colors.white.withValues(alpha: 0.12)
                                        : Colors.grey.shade300,
                                  ),
                                  Expanded(
                                    child: _buildSubjectStatItem(
                                      context,
                                      label: l10n.percentage,
                                      value: eval.isAbsent ? '-' : '${eval.percentage.toStringAsFixed(1)}%',
                                    ),
                                  ),
                                  Container(
                                    height: 26,
                                    width: 1,
                                    color: Theme.of(context).brightness == Brightness.dark
                                        ? Colors.white.withValues(alpha: 0.12)
                                        : Colors.grey.shade300,
                                  ),
                                  Expanded(
                                    child: _buildSubjectStatItem(
                                      context,
                                      label: l10n.grade,
                                      value: eval.isAbsent ? '-' : eval.grade,
                                      valueColor: eval.isAbsent
                                          ? Colors.orange
                                          : (eval.isPassed ? AppTheme.primaryColor : Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (mark.remarks != null && mark.remarks!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                '${l10n.marksRemarks}: ${mark.remarks}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontStyle: FontStyle.italic,
                                  color: Theme.of(context).brightness == Brightness.dark
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryItem({required String label, required String value}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubjectStatItem(
    BuildContext context, {
    required String label,
    required String value,
    Color? valueColor,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: valueColor ?? (isDark ? Colors.white : Colors.black87),
            ),
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white70 : Colors.grey.shade600,
            ),
          ),
        ),
      ],
    );
  }
}
