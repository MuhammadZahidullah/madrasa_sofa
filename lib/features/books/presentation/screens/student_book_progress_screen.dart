import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/subjects/domain/entities/subject.dart';
import 'package:madrasa_soffa/features/subjects/presentation/providers/subject_provider.dart';
import 'package:madrasa_soffa/features/books/domain/entities/lesson_progress.dart';
import 'package:madrasa_soffa/features/books/domain/services/book_progress_calculator.dart';
import 'package:madrasa_soffa/features/books/presentation/providers/book_progress_provider.dart';

class StudentBookProgressScreen extends StatefulWidget {
  const StudentBookProgressScreen({super.key});

  @override
  State<StudentBookProgressScreen> createState() =>
      _StudentBookProgressScreenState();
}

class _StudentBookProgressScreenState extends State<StudentBookProgressScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final subjectProvider =
        Provider.of<SubjectProvider>(context, listen: false);
    final bookProgressProvider =
        Provider.of<BookProgressProvider>(context, listen: false);

    final studentId = authProvider.appUser?.studentId;

    await Future.wait([
      if (subjectProvider.subjects.isEmpty) subjectProvider.fetchSubjects(),
      if (studentId != null && studentId.isNotEmpty)
        bookProgressProvider.fetchProgressForStudent(studentId),
    ]);
  }

  String _getLocalizedSubjectName(BuildContext context, Subject subject) {
    final languageCode = Localizations.localeOf(context).languageCode;
    switch (languageCode) {
      case 'ur':
        return subject.nameUr.trim().isNotEmpty
            ? subject.nameUr
            : subject.nameEn;
      case 'ar':
        return subject.nameAr.trim().isNotEmpty
            ? subject.nameAr
            : subject.nameEn;
      case 'en':
      default:
        return subject.nameEn.trim().isNotEmpty
            ? subject.nameEn
            : (subject.nameUr.trim().isNotEmpty
                ? subject.nameUr
                : subject.nameAr);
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
          title: Text(l10n.myProgress),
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
        title: Text(l10n.myProgress),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer2<SubjectProvider, BookProgressProvider>(
        builder: (context, subjectProvider, bookProgressProvider, _) {
          if (subjectProvider.isLoading || bookProgressProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (bookProgressProvider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: Colors.redAccent),
                    const SizedBox(height: 12),
                    Text(
                      bookProgressProvider.errorMessage!,
                      style: const TextStyle(color: Colors.redAccent),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      onPressed: _loadData,
                      label: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            );
          }

          final activeSubjects =
              subjectProvider.subjects.where((s) => s.isActive).toList();
          final progressList = bookProgressProvider.studentProgress;

          // Compute overall progress metrics
          int totalCompleted = 0;
          int totalLessons = 0;
          for (final p in progressList) {
            totalCompleted += p.completedLessons;
            totalLessons += p.totalLessons;
          }

          final overallPercentage = BookProgressCalculator.calculateProgressPercentage(
            totalCompleted,
            totalLessons,
          );
          final hasTrackedRecords = progressList.isNotEmpty && totalLessons > 0;
          final isOverallBehind = hasTrackedRecords &&
              BookProgressCalculator.isBehind(overallPercentage);

          return RefreshIndicator(
            onRefresh: _loadData,
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildOverallProgressCard(
                  context: context,
                  overallPercentage: overallPercentage,
                  totalCompleted: totalCompleted,
                  totalLessons: totalLessons,
                  hasTrackedRecords: hasTrackedRecords,
                  isBehind: isOverallBehind,
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.bookWiseProgress,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (activeSubjects.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        children: [
                          const Icon(Icons.menu_book,
                              size: 48, color: Colors.grey),
                          const SizedBox(height: 8),
                          Text(
                            l10n.noBooksAvailable,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...activeSubjects.map((subject) {
                    LessonProgress? progress;
                    for (var p in progressList) {
                      if (p.subjectId == subject.id) {
                        progress = p;
                        break;
                      }
                    }
                    return _buildSubjectProgressCard(
                      context: context,
                      subject: subject,
                      progress: progress,
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverallProgressCard({
    required BuildContext context,
    required double overallPercentage,
    required int totalCompleted,
    required int totalLessons,
    required bool hasTrackedRecords,
    required bool isBehind,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final progressColor =
        overallPercentage >= 50.0 ? Colors.green : Colors.orange;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            // Simple circular progress indicator
            SizedBox(
              width: 80,
              height: 80,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: (overallPercentage / 100.0).clamp(0.0, 1.0),
                    strokeWidth: 8,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                  ),
                  Center(
                    child: Text(
                      '${overallPercentage.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: progressColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            // Overall stats
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.overallProgress,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (hasTrackedRecords) ...[
                    Text(
                      l10n.lessonsCompletedOutOf(
                        totalCompleted.toString(),
                        totalLessons.toString(),
                      ),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isBehind
                            ? Colors.redAccent.withValues(alpha: 0.12)
                            : Colors.green.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isBehind ? l10n.behind : l10n.onTrack,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isBehind ? Colors.redAccent : Colors.green,
                        ),
                      ),
                    ),
                  ] else ...[
                    Text(
                      l10n.noProgressRecordedYet,
                      style: TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectProgressCard({
    required BuildContext context,
    required Subject subject,
    required LessonProgress? progress,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final subjectName = _getLocalizedSubjectName(context, subject);

    final completed = progress?.completedLessons ?? 0;
    final total = progress?.totalLessons ?? 0;
    final pct = progress?.progressPercentage ?? 0.0;
    final hasTracked = progress != null && total > 0;
    final remaining = hasTracked ? (total - completed).clamp(0, total) : 0;
    final progressColor = pct >= 50.0 ? Colors.green : Colors.orange;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                    subjectName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: progressColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${pct.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: progressColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (pct / 100.0).clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              ),
            ),
            const SizedBox(height: 10),
            // Lessons breakdown
            if (hasTracked)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${l10n.completedLessons}: $completed',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    '${l10n.remainingLessons}: $remaining',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    '${l10n.totalLessons}: $total',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              )
            else
              Text(
                l10n.zeroLessonsNotice,
                style: const TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

