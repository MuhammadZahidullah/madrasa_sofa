import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/classes/domain/entities/madrasa_class.dart';
import 'package:madrasa_soffa/features/classes/presentation/providers/madrasa_class_provider.dart';
import 'package:madrasa_soffa/features/subjects/domain/entities/subject.dart';
import 'package:madrasa_soffa/features/subjects/presentation/providers/subject_provider.dart';

enum ActivityType {
  student,
  fee,
  lesson,
}

enum ActivityFilterTab {
  all,
  students,
  fees,
  lessons,
}

class AdminActivityItem {
  final String id;
  final ActivityType type;
  final String title;
  final String description;
  final DateTime timestamp;
  final String? badgeText;

  const AdminActivityItem({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.timestamp,
    this.badgeText,
  });
}

class AdminActivitiesScreen extends StatefulWidget {
  final FirebaseFirestore? firestore;

  const AdminActivitiesScreen({
    super.key,
    this.firestore,
  });

  @override
  State<AdminActivitiesScreen> createState() => _AdminActivitiesScreenState();
}

class _AdminActivitiesScreenState extends State<AdminActivitiesScreen> {
  ActivityFilterTab _selectedFilter = ActivityFilterTab.all;
  bool _isLoading = true;
  String? _errorMessage;
  List<AdminActivityItem> _activities = [];

  final Map<String, String> _studentNames = {};
  final Map<String, String> _classNames = {};
  final Map<String, String> _subjectNames = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndFetch();
    });
  }

  void _checkAndFetch() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isAdmin = authProvider.appUser?.role == 'admin' &&
        (authProvider.appUser?.isActive ?? false);

    if (isAdmin) {
      _fetchActivities();
    } else {
      setState(() {
        _isLoading = false;
      });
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

  Future<void> _fetchActivities() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final firestore = widget.firestore ?? FirebaseFirestore.instance;
      final l10n = AppLocalizations.of(context)!;

      // Populate class names
      final classProvider =
          Provider.of<MadrasaClassProvider>(context, listen: false);
      if (classProvider.classes.isEmpty && !classProvider.isLoading) {
        await classProvider.fetchClasses();
      }
      for (final c in classProvider.classes) {
        _classNames[c.id] = _getLocalizedClassName(context, c);
      }

      // Populate subject names
      final subjectProvider =
          Provider.of<SubjectProvider>(context, listen: false);
      if (subjectProvider.subjects.isEmpty && !subjectProvider.isLoading) {
        await subjectProvider.fetchSubjects();
      }
      for (final s in subjectProvider.subjects) {
        _subjectNames[s.id] = _getLocalizedSubjectName(context, s);
      }

      // Query latest 10 student registrations, 10 fee payments, 10 lesson progress updates scoped to active institution
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final instId = authProvider.currentInstitutionId;

      Query<Map<String, dynamic>> studentsQueryRef = firestore.collection('students');
      Query<Map<String, dynamic>> feesQueryRef = firestore.collection('feePayments');
      Query<Map<String, dynamic>> lessonsQueryRef = firestore.collection('lessonProgress');

      if (instId != null && instId.isNotEmpty) {
        studentsQueryRef = studentsQueryRef.where('institutionId', isEqualTo: instId);
        feesQueryRef = feesQueryRef.where('institutionId', isEqualTo: instId);
        lessonsQueryRef = lessonsQueryRef.where('institutionId', isEqualTo: instId);
      }

      final studentsQuery = studentsQueryRef
          .orderBy('createdAt', descending: true)
          .limit(10)
          .get();

      final feesQuery = feesQueryRef
          .orderBy('createdAt', descending: true)
          .limit(10)
          .get();

      final lessonsQuery = lessonsQueryRef
          .orderBy('updatedAt', descending: true)
          .limit(10)
          .get();

      final results = await Future.wait([
        studentsQuery,
        feesQuery,
        lessonsQuery,
      ]);

      final studentsSnap = results[0];
      final feesSnap = results[1];
      final lessonsSnap = results[2];

      // Cache student names from the fetched students
      for (final doc in studentsSnap.docs) {
        final data = doc.data();
        final name = (data['name'] as String?)?.trim() ?? '';
        if (name.isNotEmpty) {
          _studentNames[doc.id] = name;
        }
      }

      // Collect any missing student IDs needed for fee payments and lesson progress
      final missingStudentIds = <String>{};
      for (final doc in feesSnap.docs) {
        final sId = (doc.data()['studentId'] as String?)?.trim() ?? '';
        if (sId.isNotEmpty && !_studentNames.containsKey(sId)) {
          missingStudentIds.add(sId);
        }
      }
      for (final doc in lessonsSnap.docs) {
        final sId = (doc.data()['studentId'] as String?)?.trim() ?? '';
        if (sId.isNotEmpty && !_studentNames.containsKey(sId)) {
          missingStudentIds.add(sId);
        }
      }

      // Fetch only the missing student records individually without fetching the whole collection
      if (missingStudentIds.isNotEmpty) {
        final lookupFutures = missingStudentIds.map(
          (id) => firestore.collection('students').doc(id).get(),
        );
        final fetchedDocs = await Future.wait(lookupFutures);
        for (final doc in fetchedDocs) {
          if (doc.exists) {
            final data = doc.data();
            final name = (data?['name'] as String?)?.trim() ?? '';
            if (name.isNotEmpty) {
              _studentNames[doc.id] = name;
            }
          }
        }
      }

      final items = <AdminActivityItem>[];

      // 1. Process Student Registrations
      for (final doc in studentsSnap.docs) {
        final data = doc.data();
        final name = (data['name'] as String?)?.trim() ?? '';
        final rollNumber = (data['rollNumber'] as String?)?.trim() ?? '';
        final classId = (data['classId'] as String?)?.trim() ?? '';
        final createdAt = data['createdAt'] != null
            ? (data['createdAt'] as Timestamp).toDate()
            : DateTime.now();

        final className = _classNames[classId] ?? '';
        final List<String> details = [];
        if (rollNumber.isNotEmpty) {
          details.add('${l10n.rollNumberPrefix} $rollNumber');
        }
        if (className.isNotEmpty) {
          details.add(className);
        }

        items.add(
          AdminActivityItem(
            id: 'student_${doc.id}',
            type: ActivityType.student,
            title: name.isNotEmpty ? name : l10n.studentRegistration,
            description: details.join(' • '),
            timestamp: createdAt,
            badgeText: l10n.studentRegistration,
          ),
        );
      }

      // 2. Process Fee Payments
      for (final doc in feesSnap.docs) {
        final data = doc.data();
        final amountNum = (data['amount'] as num?)?.toDouble() ?? 0.0;
        final studentId = (data['studentId'] as String?)?.trim() ?? '';
        final classId = (data['classId'] as String?)?.trim() ?? '';
        final createdAt = data['createdAt'] != null
            ? (data['createdAt'] as Timestamp).toDate()
            : DateTime.now();

        final amountStr = amountNum % 1 == 0
            ? amountNum.toInt().toString()
            : amountNum.toStringAsFixed(0);
        final title = l10n.currencyFormat(amountStr);

        final studentName = _studentNames[studentId] ?? '';
        final className = _classNames[classId] ?? '';
        final List<String> details = [];
        if (studentName.isNotEmpty) {
          details.add(studentName);
        }
        if (className.isNotEmpty) {
          details.add(className);
        }

        items.add(
          AdminActivityItem(
            id: 'fee_${doc.id}',
            type: ActivityType.fee,
            title: title,
            description: details.isNotEmpty
                ? details.join(' • ')
                : l10n.feePayment,
            timestamp: createdAt,
            badgeText: l10n.feePayment,
          ),
        );
      }

      // 3. Process Lesson Progress Updates
      for (final doc in lessonsSnap.docs) {
        final data = doc.data();
        final studentId = (data['studentId'] as String?)?.trim() ?? '';
        final subjectId = (data['subjectId'] as String?)?.trim() ?? '';
        final classId = (data['classId'] as String?)?.trim() ?? '';
        final completed = (data['completedLessons'] as num?)?.toInt() ?? 0;
        final total = (data['totalLessons'] as num?)?.toInt() ?? 0;
        final updatedAt = data['updatedAt'] != null
            ? (data['updatedAt'] as Timestamp).toDate()
            : DateTime.now();

        final title = l10n.lessonsCompletedOutOf(
          completed.toString(),
          total.toString(),
        );

        final studentName = _studentNames[studentId] ?? '';
        final subjectName = _subjectNames[subjectId] ?? '';
        final className = _classNames[classId] ?? '';

        final List<String> details = [];
        if (studentName.isNotEmpty) {
          details.add(studentName);
        }
        if (subjectName.isNotEmpty) {
          details.add(subjectName);
        }
        if (className.isNotEmpty) {
          details.add(className);
        }

        items.add(
          AdminActivityItem(
            id: 'lesson_${doc.id}',
            type: ActivityType.lesson,
            title: title,
            description: details.join(' • '),
            timestamp: updatedAt,
            badgeText: l10n.lessonProgress,
          ),
        );
      }

      // Combine and sort newest first
      items.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      if (mounted) {
        setState(() {
          _activities = items;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  List<AdminActivityItem> _getFilteredActivities() {
    switch (_selectedFilter) {
      case ActivityFilterTab.students:
        return _activities
            .where((item) => item.type == ActivityType.student)
            .toList();
      case ActivityFilterTab.fees:
        return _activities
            .where((item) => item.type == ActivityType.fee)
            .toList();
      case ActivityFilterTab.lessons:
        return _activities
            .where((item) => item.type == ActivityType.lesson)
            .toList();
      case ActivityFilterTab.all:
        return _activities;
    }
  }

  String _formatDateTime(BuildContext context, DateTime dt) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final isToday =
        dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday = dt.year == yesterday.year &&
        dt.month == yesterday.month &&
        dt.day == yesterday.day;

    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final timeStr = '$hour:$minute $period';

    if (isToday) {
      return '${l10n.today}, $timeStr';
    } else if (isYesterday) {
      return '${l10n.yesterday}, $timeStr';
    } else {
      final year = dt.year;
      final month = dt.month.toString().padLeft(2, '0');
      final day = dt.day.toString().padLeft(2, '0');
      return '$year-$month-$day, $timeStr';
    }
  }

  Color _getBadgeColor(ActivityType type) {
    switch (type) {
      case ActivityType.student:
        return AppTheme.primaryColor;
      case ActivityType.fee:
        return Colors.amber.shade800;
      case ActivityType.lesson:
        return Colors.teal;
    }
  }

  IconData _getActivityIcon(ActivityType type) {
    switch (type) {
      case ActivityType.student:
        return Icons.person_add_alt_1_rounded;
      case ActivityType.fee:
        return Icons.payments_rounded;
      case ActivityType.lesson:
        return Icons.menu_book_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authProvider = Provider.of<AuthProvider>(context);
    final isAdmin = authProvider.appUser?.role == 'admin' &&
        (authProvider.appUser?.isActive ?? false);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.allActivities,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: l10n.retry,
              onPressed: _isLoading ? null : _fetchActivities,
            ),
        ],
      ),
      body: !isAdmin
          ? _buildAccessDenied(context, l10n)
          : SafeArea(
              child: Column(
                children: [
                  _buildFilterBar(context, l10n),
                  Expanded(
                    child: _buildBody(context, l10n, isDark),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildAccessDenied(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.lock_outline,
              size: 64,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.accessDeniedAdminOnly,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context, AppLocalizations l10n) {
    final totalCount = _activities.length;
    final studentsCount =
        _activities.where((a) => a.type == ActivityType.student).length;
    final feesCount =
        _activities.where((a) => a.type == ActivityType.fee).length;
    final lessonsCount =
        _activities.where((a) => a.type == ActivityType.lesson).length;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          _buildFilterChip(
            label: '${l10n.all} ($totalCount)',
            tab: ActivityFilterTab.all,
            color: AppTheme.primaryColor,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: '${l10n.students} ($studentsCount)',
            tab: ActivityFilterTab.students,
            color: AppTheme.primaryColor,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: '${l10n.fees} ($feesCount)',
            tab: ActivityFilterTab.fees,
            color: Colors.amber.shade800,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: '${l10n.lessons} ($lessonsCount)',
            tab: ActivityFilterTab.lessons,
            color: Colors.teal,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required ActivityFilterTab tab,
    required Color color,
  }) {
    final isSelected = _selectedFilter == tab;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _selectedFilter = tab;
        });
      },
      selectedColor: color.withValues(alpha: 0.18),
      labelStyle: TextStyle(
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        color: isSelected ? color : null,
      ),
      side: BorderSide(
        color: isSelected ? color : Colors.grey.withValues(alpha: 0.3),
        width: isSelected ? 1.5 : 1,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    bool isDark,
  ) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 56,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.failedToLoadActivities,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _fetchActivities,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.retry),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final filtered = _getFilteredActivities();

    if (filtered.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchActivities,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.45,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.history_toggle_off_rounded,
                        size: 64,
                        color: isDark ? Colors.grey[600] : Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.noActivitiesFound,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.noActivitiesDescription,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchActivities,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: filtered.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = filtered[index];
          final color = _getBadgeColor(item.type);
          final icon = _getActivityIcon(item.type);
          final timeStr = _formatDateTime(context, item.timestamp);

          return Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.06),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  item.badgeText ?? '',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: color,
                                  ),
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.access_time_rounded,
                                    size: 12,
                                    color: isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    timeStr,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          softWrap: true,
                        ),
                        if (item.description.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            item.description,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? Colors.grey[300]
                                  : Colors.grey[700],
                            ),
                            softWrap: true,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

