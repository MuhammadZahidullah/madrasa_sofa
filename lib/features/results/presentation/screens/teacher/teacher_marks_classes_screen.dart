import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import '../../../../auth/presentation/providers/auth_provider.dart';
import '../../../../classes/presentation/providers/madrasa_class_provider.dart';
import '../../../../classes/domain/entities/madrasa_class.dart';
import '../../../../subjects/presentation/providers/subject_provider.dart';
import '../../../../subjects/domain/entities/subject.dart';
import '../../../../teaching_assignments/presentation/providers/teaching_assignment_provider.dart';
import 'enter_marks_screen.dart';

class TeacherMarksClassesScreen extends StatefulWidget {
  const TeacherMarksClassesScreen({super.key});

  @override
  State<TeacherMarksClassesScreen> createState() =>
      _TeacherMarksClassesScreenState();
}

class _TeacherMarksClassesScreenState extends State<TeacherMarksClassesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final assignmentProvider =
          Provider.of<TeachingAssignmentProvider>(context, listen: false);
      final classProvider =
          Provider.of<MadrasaClassProvider>(context, listen: false);
      final subjectProvider =
          Provider.of<SubjectProvider>(context, listen: false);

      final teacherId = authProvider.appUser?.teacherId;
      if (teacherId != null && teacherId.isNotEmpty) {
        assignmentProvider.fetchAssignmentsForTeacher(teacherId);
        classProvider.fetchClasses();
        subjectProvider.fetchSubjects();
      }
    });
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
    final teacherId = authProvider.appUser?.teacherId;

    if (teacherId == null || teacherId.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.enterMarks),
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Text(l10n.teacherNotLinked),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.enterMarks),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer3<TeachingAssignmentProvider, MadrasaClassProvider,
          SubjectProvider>(
        builder: (context, assignmentProvider, classProvider, subjectProvider, _) {
          if (assignmentProvider.isLoading ||
              classProvider.isLoading ||
              subjectProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final assignments = assignmentProvider
              .getAssignmentsForTeacher(teacherId)
              .where((a) => a.isActive)
              .toList();

          if (assignments.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.assignment_outlined,
                      size: 64,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.noClassesAssignedToYou,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.grey.shade700,
                          ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: assignments.length,
            itemBuilder: (context, index) {
              final assignment = assignments[index];

              MadrasaClass? madrasaClass;
              try {
                madrasaClass = classProvider.classes.firstWhere(
                  (c) => c.id == assignment.classId,
                );
              } catch (_) {
                madrasaClass = null;
              }

              Subject? subject;
              try {
                subject = subjectProvider.subjects.firstWhere(
                  (s) => s.id == assignment.subjectId,
                );
              } catch (_) {
                subject = null;
              }

              final className = madrasaClass != null
                  ? _getLocalizedClassName(context, madrasaClass)
                  : assignment.classId;

              final subjectName = subject != null
                  ? _getLocalizedSubjectName(context, subject)
                  : assignment.subjectId;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.12),
                    child: Icon(
                      Icons.book_outlined,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  title: Text(
                    className,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    subjectName,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 14,
                    ),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    if (madrasaClass == null || subject == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Class or subject details missing.'),
                        ),
                      );
                      return;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EnterMarksScreen(
                          madrasaClass: madrasaClass!,
                          subject: subject!,
                          teacherId: teacherId,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
