import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/classes/domain/entities/madrasa_class.dart';
import 'package:madrasa_soffa/features/classes/presentation/providers/madrasa_class_provider.dart';
import 'package:madrasa_soffa/features/subjects/domain/entities/subject.dart';
import 'package:madrasa_soffa/features/subjects/presentation/providers/subject_provider.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/features/students/presentation/providers/student_provider.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/entities/teaching_assignment.dart';
import 'package:madrasa_soffa/features/teaching_assignments/presentation/providers/teaching_assignment_provider.dart';
import 'package:madrasa_soffa/features/books/domain/entities/book_progress.dart';
import 'package:madrasa_soffa/features/books/presentation/providers/book_progress_provider.dart';

class TeacherLessonProgressScreen extends StatefulWidget {
  final String? initialClassId;
  final String? initialSubjectId;

  const TeacherLessonProgressScreen({
    super.key,
    this.initialClassId,
    this.initialSubjectId,
  });

  @override
  State<TeacherLessonProgressScreen> createState() =>
      _TeacherLessonProgressScreenState();
}

class _TeacherLessonProgressScreenState
    extends State<TeacherLessonProgressScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedClassId;
  String? _selectedSubjectId;
  String _searchQuery = '';
  bool _isInitialLoading = true;
  final Set<String> _savingStudentIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final assignmentProvider =
        Provider.of<TeachingAssignmentProvider>(context, listen: false);
    final classProvider =
        Provider.of<MadrasaClassProvider>(context, listen: false);
    final subjectProvider =
        Provider.of<SubjectProvider>(context, listen: false);

    final teacherId = authProvider.appUser?.teacherId;
    if (teacherId == null || teacherId.isEmpty) {
      if (mounted) {
        setState(() => _isInitialLoading = false);
      }
      return;
    }

    await assignmentProvider.fetchAssignmentsForTeacher(teacherId);
    if (classProvider.classes.isEmpty) {
      await classProvider.fetchClasses();
    }
    if (subjectProvider.subjects.isEmpty) {
      await subjectProvider.fetchSubjects();
    }

    final assignments = assignmentProvider
        .getAssignmentsForTeacher(teacherId)
        .where((a) => a.isActive)
        .toList();

    if (assignments.isNotEmpty) {
      final assignedClassIds = assignments.map((a) => a.classId).toSet();
      String? targetClassId = widget.initialClassId;
      if (targetClassId == null || !assignedClassIds.contains(targetClassId)) {
        targetClassId = assignments.first.classId;
      }

      final subjectsForClass = assignments
          .where((a) => a.classId == targetClassId)
          .map((a) => a.subjectId)
          .toSet();

      String? targetSubjectId = widget.initialSubjectId;
      if (targetSubjectId == null ||
          !subjectsForClass.contains(targetSubjectId)) {
        targetSubjectId =
            subjectsForClass.isNotEmpty ? subjectsForClass.first : null;
      }

      _selectedClassId = targetClassId;
      _selectedSubjectId = targetSubjectId;

      await _loadClassAndSubjectData(targetClassId, targetSubjectId);
    }

    if (mounted) {
      setState(() => _isInitialLoading = false);
    }
  }

  Future<void> _loadClassAndSubjectData(String classId, String? subjectId) async {
    final studentProvider =
        Provider.of<StudentProvider>(context, listen: false);
    final subjectProvider =
        Provider.of<SubjectProvider>(context, listen: false);
    final bookProgressProvider =
        Provider.of<BookProgressProvider>(context, listen: false);

    await studentProvider.fetchStudentsByClassId(classId);

    if (bookProgressProvider.repository != null &&
        subjectId != null &&
        subjectId.isNotEmpty) {
      await bookProgressProvider.fetchClassAndSubjectProgress(
        classId: classId,
        subjectId: subjectId,
        students: studentProvider.students,
        subjects: subjectProvider.subjects,
      );
    }
  }

  void _onClassChanged(String newClassId, List<TeachingAssignment> assignments) {
    if (_selectedClassId == newClassId) return;

    final subjectsForClass = assignments
        .where((a) => a.classId == newClassId)
        .map((a) => a.subjectId)
        .toSet();

    final newSubjectId =
        subjectsForClass.isNotEmpty ? subjectsForClass.first : null;

    setState(() {
      _selectedClassId = newClassId;
      _selectedSubjectId = newSubjectId;
    });

    _loadClassAndSubjectData(newClassId, newSubjectId);
  }

  void _onSubjectChanged(String newSubjectId) {
    if (_selectedSubjectId == newSubjectId) return;
    setState(() {
      _selectedSubjectId = newSubjectId;
    });
    if (_selectedClassId != null) {
      _loadClassAndSubjectData(_selectedClassId!, newSubjectId);
    }
  }

  Future<void> _updateStudentLessons({
    required Student student,
    required int completedLessons,
    required int totalLessons,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final studentProvider =
        Provider.of<StudentProvider>(context, listen: false);
    final subjectProvider =
        Provider.of<SubjectProvider>(context, listen: false);
    final bookProgressProvider =
        Provider.of<BookProgressProvider>(context, listen: false);

    final teacherId = authProvider.appUser?.teacherId;
    if (teacherId == null ||
        _selectedClassId == null ||
        _selectedSubjectId == null) {
      return;
    }

    if (completedLessons < 0 ||
        totalLessons <= 0 ||
        completedLessons > totalLessons) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.invalidLessonCount),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      _savingStudentIds.add(student.id);
    });

    final success = await bookProgressProvider.updateStudentProgress(
      classId: _selectedClassId!,
      subjectId: _selectedSubjectId!,
      studentId: student.id,
      completedLessons: completedLessons,
      totalLessons: totalLessons,
      teacherId: teacherId,
      students: studentProvider.students,
      subjects: subjectProvider.subjects,
    );

    if (mounted) {
      setState(() {
        _savingStudentIds.remove(student.id);
      });

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.progressUpdatedSuccess),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              bookProgressProvider.errorMessage ?? l10n.progressUpdateFailed,
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _showEditProgressDialog({
    required Student student,
    required int currentCompleted,
    required int currentTotal,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final completedController =
        TextEditingController(text: currentCompleted.toString());
    final totalController = TextEditingController(
      text: (currentTotal > 0 ? currentTotal : 20).toString(),
    );
    String? dialogError;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                l10n.updateLessonProgress,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.rollNumberPrefix}${student.rollNumber} • ${student.fatherName}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: completedController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.completedLessons,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: totalController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.totalLessons,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    if (dialogError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        dialogError!,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: Text(l10n.cancel),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final completed =
                        int.tryParse(completedController.text.trim());
                    final total = int.tryParse(totalController.text.trim());

                    if (completed == null || total == null) {
                      setDialogState(() {
                        dialogError = l10n.invalidLessonCount;
                      });
                      return;
                    }

                    if (completed < 0 || total <= 0 || completed > total) {
                      setDialogState(() {
                        dialogError = l10n.invalidLessonCount;
                      });
                      return;
                    }

                    Navigator.pop(dialogCtx);
                    _updateStudentLessons(
                      student: student,
                      completedLessons: completed,
                      totalLessons: total,
                    );
                  },
                  child: Text(l10n.save),
                ),
              ],
            );
          },
        );
      },
    );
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
    final teacherId = authProvider.appUser?.teacherId;

    if (teacherId == null || teacherId.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.teacherLessonProgress),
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
        title: Text(l10n.teacherLessonProgress),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer4<TeachingAssignmentProvider, MadrasaClassProvider,
          SubjectProvider, BookProgressProvider>(
        builder: (context, assignmentProvider, classProvider, subjectProvider,
            bookProgressProvider, _) {
          if (_isInitialLoading ||
              assignmentProvider.isLoading ||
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
                      Icons.menu_book_outlined,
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

          // Build assigned classes list
          final assignedClassIds = assignments.map((a) => a.classId).toSet();
          final assignedClasses = classProvider.classes
              .where((c) => assignedClassIds.contains(c.id))
              .toList();

          // Build assigned subjects for the selected class
          final assignedSubjectIds = assignments
              .where((a) => a.classId == _selectedClassId)
              .map((a) => a.subjectId)
              .toSet();
          final assignedSubjects = subjectProvider.subjects
              .where((s) => assignedSubjectIds.contains(s.id))
              .toList();

          return Column(
            children: [
              _buildSelectorHeader(
                context: context,
                assignedClasses: assignedClasses,
                assignedSubjects: assignedSubjects,
                assignments: assignments,
              ),
              _buildSearchBar(context),
              Expanded(
                child: _buildStudentList(
                  context: context,
                  bookProgressProvider: bookProgressProvider,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSelectorHeader({
    required BuildContext context,
    required List<MadrasaClass> assignedClasses,
    required List<Subject> assignedSubjects,
    required List<TeachingAssignment> assignments,
  }) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Class Dropdown
          Expanded(
            flex: 3,
            child: DropdownButtonFormField<String>(
              isExpanded: true,
              value: assignedClasses.any((c) => c.id == _selectedClassId)
                  ? _selectedClassId
                  : (assignedClasses.isNotEmpty
                      ? assignedClasses.first.id
                      : null),
              decoration: InputDecoration(
                labelText: l10n.selectClass,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: assignedClasses.map((cls) {
                return DropdownMenuItem<String>(
                  value: cls.id,
                  child: Text(
                    _getLocalizedClassName(context, cls),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  _onClassChanged(val, assignments);
                }
              },
            ),
          ),
          const SizedBox(width: 10),
          // Subject Dropdown
          Expanded(
            flex: 3,
            child: DropdownButtonFormField<String>(
              isExpanded: true,
              value: assignedSubjects.any((s) => s.id == _selectedSubjectId)
                  ? _selectedSubjectId
                  : (assignedSubjects.isNotEmpty
                      ? assignedSubjects.first.id
                      : null),
              decoration: InputDecoration(
                labelText: l10n.selectSubject,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: assignedSubjects.isEmpty
                  ? [
                      DropdownMenuItem<String>(
                        value: null,
                        child: Text(
                          l10n.noSubjectsAssigned,
                          overflow: TextOverflow.ellipsis,
                        ),
                      )
                    ]
                  : assignedSubjects.map((sub) {
                      return DropdownMenuItem<String>(
                        value: sub.id,
                        child: Text(
                          _getLocalizedSubjectName(context, sub),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
              onChanged: (val) {
                if (val != null) {
                  _onSubjectChanged(val);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: l10n.searchStudentsPrompt,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onChanged: (val) {
          setState(() {
            _searchQuery = val.trim().toLowerCase();
          });
        },
      ),
    );
  }

  Widget _buildStudentList({
    required BuildContext context,
    required BookProgressProvider bookProgressProvider,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final studentProvider = Provider.of<StudentProvider>(context);

    if (bookProgressProvider.isLoading || studentProvider.isLoading) {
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
                onPressed: () {
                  if (_selectedClassId != null) {
                    _loadClassAndSubjectData(
                      _selectedClassId!,
                      _selectedSubjectId,
                    );
                  }
                },
                label: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    final enrolledStudents = studentProvider.students
        .where((s) => s.classId == _selectedClassId && s.isActive)
        .toList();

    final filteredStudents = enrolledStudents.where((s) {
      if (_searchQuery.isEmpty) return true;
      final nameMatches = s.name.toLowerCase().contains(_searchQuery);
      final rollMatches = s.rollNumber.toLowerCase().contains(_searchQuery);
      final fatherMatches = s.fatherName.toLowerCase().contains(_searchQuery);
      return nameMatches || rollMatches || fatherMatches;
    }).toList();

    return RefreshIndicator(
      onRefresh: () async {
        if (_selectedClassId != null) {
          await _loadClassAndSubjectData(
            _selectedClassId!,
            _selectedSubjectId,
          );
        }
      },
      child: filteredStudents.isEmpty
          ? ListView(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.only(top: 80, left: 24, right: 24),
                  child: Text(
                    _searchQuery.isNotEmpty
                        ? l10n.noStudentsMatchingSearch
                        : l10n.noStudentsInClass,
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredStudents.length,
              itemBuilder: (context, index) {
                final student = filteredStudents[index];
                return _buildStudentCard(
                  context: context,
                  student: student,
                  bookProgressProvider: bookProgressProvider,
                );
              },
            ),
    );
  }

  Widget _buildStudentCard({
    required BuildContext context,
    required Student student,
    required BookProgressProvider bookProgressProvider,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final isSaving = _savingStudentIds.contains(student.id);

    // Look up this student's progress for the selected subject
    StudentSubjectProgress? subjectProgress;
    for (var sp in bookProgressProvider.allStudentProgress) {
      if (sp.studentId == student.id) {
        for (var sub in sp.subjectProgresses) {
          if (sub.subjectId == _selectedSubjectId) {
            subjectProgress = sub;
            break;
          }
        }
        break;
      }
    }

    final completed = subjectProgress?.completedLessons ?? 0;
    final total = (subjectProgress != null && subjectProgress.totalLessons > 0)
        ? subjectProgress.totalLessons
        : 20;
    final pct = subjectProgress?.progressPercentage ?? 0.0;
    final isBehind = subjectProgress?.isBehind ?? false;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${l10n.rollNumberPrefix}${student.rollNumber} • ${student.fatherName}',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isBehind
                        ? Colors.redAccent.withValues(alpha: 0.12)
                        : Colors.green.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isBehind ? l10n.behind : l10n.onTrack,
                    style: TextStyle(
                      fontSize: 12,
                      color: isBehind ? Colors.redAccent : Colors.green,
                      fontWeight: FontWeight.bold,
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
                minHeight: 6,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  pct >= 50 ? Colors.green : Colors.orange,
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Lesson Count and Action Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l10n.lessonsCompletedOutOf(
                      completed.toString(),
                      total.toString(),
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                if (isSaving)
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        iconSize: 22,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(),
                        color: completed > 0 ? Colors.redAccent : Colors.grey,
                        tooltip: 'Decrease',
                        onPressed: completed > 0
                            ? () {
                                _updateStudentLessons(
                                  student: student,
                                  completedLessons: completed - 1,
                                  totalLessons: total,
                                );
                              }
                            : null,
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        iconSize: 22,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(),
                        color:
                            completed < total ? Colors.green : Colors.grey,
                        tooltip: 'Increase',
                        onPressed: completed < total
                            ? () {
                                _updateStudentLessons(
                                  student: student,
                                  completedLessons: completed + 1,
                                  totalLessons: total,
                                );
                              }
                            : null,
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        iconSize: 22,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(),
                        color: AppTheme.primaryColor,
                        tooltip: l10n.edit,
                        onPressed: () {
                          _showEditProgressDialog(
                            student: student,
                            currentCompleted: completed,
                            currentTotal: total,
                          );
                        },
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

