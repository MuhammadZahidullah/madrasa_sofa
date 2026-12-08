import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:madrasa_soffa/features/classes/domain/entities/madrasa_class.dart';
import 'package:madrasa_soffa/features/classes/presentation/providers/madrasa_class_provider.dart';
import 'package:madrasa_soffa/features/students/presentation/providers/student_provider.dart';
import 'package:madrasa_soffa/features/subjects/presentation/providers/subject_provider.dart';
import 'package:madrasa_soffa/features/books/domain/entities/book_progress.dart';
import 'package:madrasa_soffa/features/books/presentation/providers/book_progress_provider.dart';
import 'package:madrasa_soffa/providers/lesson_provider.dart';

class AdminBookProgressScreen extends StatefulWidget {
  final String? initialClassId;

  const AdminBookProgressScreen({
    super.key,
    this.initialClassId,
  });

  @override
  State<AdminBookProgressScreen> createState() => _AdminBookProgressScreenState();
}

class _AdminBookProgressScreenState extends State<AdminBookProgressScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadData() async {
    final classProvider = Provider.of<MadrasaClassProvider>(context, listen: false);
    final subjectProvider = Provider.of<SubjectProvider>(context, listen: false);

    if (classProvider.classes.isEmpty) {
      await classProvider.fetchClasses();
    }
    if (subjectProvider.subjects.isEmpty) {
      await subjectProvider.fetchSubjects();
    }

    final activeClasses = classProvider.classes.where((c) => c.isActive).toList();
    if (activeClasses.isEmpty) return;

    String targetClassId = widget.initialClassId ?? activeClasses.first.id;
    if (!activeClasses.any((c) => c.id == targetClassId)) {
      targetClassId = activeClasses.first.id;
    }

    _selectClass(targetClassId);
  }

  void _selectClass(String classId) async {
    final studentProvider = Provider.of<StudentProvider>(context, listen: false);
    final subjectProvider = Provider.of<SubjectProvider>(context, listen: false);
    final bookProgressProvider =
        Provider.of<BookProgressProvider>(context, listen: false);
    LessonProvider? lessonProvider;
    try {
      lessonProvider = Provider.of<LessonProvider>(context, listen: false);
    } catch (_) {}

    bookProgressProvider.selectClassId(classId);

    // Ensure subjects are loaded
    if (subjectProvider.subjects.isEmpty) {
      await subjectProvider.fetchSubjects();
    }

    // Fetch students for this class
    await studentProvider.fetchStudentsByClassId(classId);

    // Load progress from Firestore if repository is available, otherwise fallback to SQLite
    if (bookProgressProvider.repository != null) {
      await bookProgressProvider.fetchClassProgress(
        classId: classId,
        students: studentProvider.students,
        subjects: subjectProvider.subjects,
      );
    } else {
      bookProgressProvider.computeProgress(
        classId: classId,
        students: studentProvider.students,
        subjects: subjectProvider.subjects,
        legacyLessons: lessonProvider?.lessons,
      );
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

  String _getLocalizedSubjectName(
    BuildContext context,
    String nameEn,
    String nameUr,
    String nameAr,
  ) {
    final languageCode = Localizations.localeOf(context).languageCode;
    switch (languageCode) {
      case 'ur':
        return nameUr.trim().isNotEmpty ? nameUr : nameEn;
      case 'ar':
        return nameAr.trim().isNotEmpty ? nameAr : nameEn;
      case 'en':
      default:
        return nameEn.trim().isNotEmpty
            ? nameEn
            : (nameUr.trim().isNotEmpty ? nameUr : nameAr);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final classProvider = Provider.of<MadrasaClassProvider>(context);
    final bookProgressProvider = Provider.of<BookProgressProvider>(context);
    final activeClasses = classProvider.classes.where((c) => c.isActive).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminBookProgress),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(
              icon: const Icon(Icons.dashboard_outlined),
              text: l10n.progressOverview,
            ),
            Tab(
              icon: const Icon(Icons.people_outline),
              text: l10n.studentProgress,
            ),
          ],
        ),
      ),
      body: classProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : activeClasses.isEmpty
              ? Center(child: Text(l10n.noClassesFound))
              : Column(
                  children: [
                    _buildFilterHeader(context, activeClasses, bookProgressProvider),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildOverviewTab(context, bookProgressProvider),
                          _buildStudentProgressTab(context, bookProgressProvider),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildFilterHeader(
    BuildContext context,
    List<MadrasaClass> activeClasses,
    BookProgressProvider provider,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final selectedClassId = provider.selectedClassId ??
        (activeClasses.isNotEmpty ? activeClasses.first.id : '');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
      child: Column(
        children: [
          Row(
            children: [
              // Class dropdown
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: activeClasses.any((c) => c.id == selectedClassId)
                      ? selectedClassId
                      : (activeClasses.isNotEmpty ? activeClasses.first.id : null),
                  decoration: InputDecoration(
                    labelText: l10n.selectClass,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: activeClasses.map((cls) {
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
                      _selectClass(val);
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              // Section filter
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: provider.selectedSection,
                  decoration: InputDecoration(
                    labelText: l10n.section,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'all',
                      child: Text(l10n.allSections, overflow: TextOverflow.ellipsis),
                    ),
                    DropdownMenuItem(
                      value: 'A',
                      child: Text(l10n.sectionA, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      provider.selectSection(val);
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(
    BuildContext context,
    BookProgressProvider provider,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final summary = provider.classSummary;
    final books = provider.bookOverviewList;

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(
                provider.errorMessage!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  if (provider.selectedClassId != null) {
                    _selectClass(provider.selectedClassId!);
                  }
                },
                label: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        if (provider.selectedClassId != null) {
          _selectClass(provider.selectedClassId!);
        }
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // KPI Metric cards
          if (summary != null) ...[
            _buildSummaryCards(context, summary),
            const SizedBox(height: 20),
          ],

          // Books / Subjects overview header
          Text(
            l10n.bookWiseProgress,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          if (books.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    const Icon(Icons.menu_book, size: 48, color: Colors.grey),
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
            ...books.map((book) => _buildBookCard(context, book)),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context, ClassProgressSummary summary) {
    final l10n = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600 ? 4 : 2;
        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.5,
          children: [
            _buildStatCard(
              context,
              l10n.totalStudents,
              '${summary.totalStudents}',
              Icons.people,
              AppTheme.primaryColor,
            ),
            _buildStatCard(
              context,
              l10n.booksCount,
              '${summary.totalBooks}',
              Icons.menu_book,
              Colors.teal,
            ),
            _buildStatCard(
              context,
              l10n.averageProgress,
              '${summary.averageProgress}%',
              Icons.trending_up,
              summary.averageProgress >= 50 ? Colors.green : Colors.orange,
            ),
            _buildStatCard(
              context,
              l10n.studentsBehind,
              '${summary.studentsBehindCount}',
              Icons.warning_amber_rounded,
              summary.studentsBehindCount > 0 ? Colors.redAccent : Colors.grey,
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookCard(BuildContext context, BookOverviewItem book) {
    final l10n = AppLocalizations.of(context)!;
    final displayName = _getLocalizedSubjectName(
      context,
      book.nameEn,
      book.nameUr,
      book.nameAr,
    );

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    displayName,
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
                    color: book.averageProgressPercentage >= 50
                        ? Colors.green.withValues(alpha: 0.12)
                        : Colors.orange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${book.averageProgressPercentage}%',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: book.averageProgressPercentage >= 50
                          ? Colors.green
                          : Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (book.averageProgressPercentage / 100.0).clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  book.averageProgressPercentage >= 50
                      ? Colors.green
                      : Colors.orange,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${l10n.totalStudents}: ${book.totalStudents}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                if (book.studentsBehindCount > 0)
                  Text(
                    '${book.studentsBehindCount} ${l10n.behind}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                else
                  Text(
                    l10n.onTrack,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentProgressTab(
    BuildContext context,
    BookProgressProvider provider,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final students = provider.filteredStudentProgress;

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(
                provider.errorMessage!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  if (provider.selectedClassId != null) {
                    _selectClass(provider.selectedClassId!);
                  }
                },
                label: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Search and filter row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: l10n.searchStudentsPrompt,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            provider.setSearchQuery('');
                          },
                        )
                      : null,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onChanged: (val) {
                  provider.setSearchQuery(val);
                },
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ChoiceChip(
                    label: Text(l10n.allStudents),
                    selected: !provider.filterBehindOnly,
                    onSelected: (selected) {
                      if (selected) {
                        provider.toggleFilterBehindOnly(false);
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(l10n.behindStudentsOnly),
                    selected: provider.filterBehindOnly,
                    selectedColor: Colors.redAccent.withValues(alpha: 0.2),
                    onSelected: (selected) {
                      provider.toggleFilterBehindOnly(selected);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),

        // Students list
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              if (provider.selectedClassId != null) {
                _selectClass(provider.selectedClassId!);
              }
            },
            child: students.isEmpty
                ? ListView(
                    children: [
                      Padding(
                        padding:
                            const EdgeInsets.only(top: 60, left: 24, right: 24),
                        child: Text(
                          _searchController.text.isNotEmpty
                              ? l10n.noStudentsMatchingSearch
                              : l10n.noStudentsInClass,
                          style:
                              const TextStyle(color: Colors.grey, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = students[index];
                      return _buildStudentCard(context, student);
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildStudentCard(BuildContext context, StudentBookProgress student) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          _showStudentDetailsModal(context, student);
        },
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
                          student.studentName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${l10n.rollNumberPrefix}${student.rollNumber} • ${student.fatherName}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (student.isBehind)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        l10n.behind,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        l10n.onTrack,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (student.overallProgressPercentage / 100.0)
                            .clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          student.overallProgressPercentage >= 50
                              ? Colors.green
                              : Colors.orange,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${student.overallProgressPercentage}%',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStudentDetailsModal(
    BuildContext context,
    StudentBookProgress student,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final classProvider =
        Provider.of<MadrasaClassProvider>(context, listen: false);
    final cls = classProvider.classes.firstWhere(
      (c) => c.id == student.classId,
      orElse: () => MadrasaClass(
        id: student.classId,
        nameEn: 'Class',
        nameUr: 'کلاس',
        nameAr: 'فصل',
        sortOrder: 0,
        createdAt: DateTime.now(),
      ),
    );
    final className = _getLocalizedClassName(context, cls);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: ListView(
                controller: scrollController,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          student.studentName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  Text(
                    '$className • ${l10n.rollNumberPrefix}${student.rollNumber}',
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),

                  Text(
                    l10n.studentProgressDetails,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (student.subjectProgresses.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.noBooksAvailable,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    ...student.subjectProgresses.map((sub) {
                      final subName = _getLocalizedSubjectName(
                        context,
                        sub.subjectNameEn,
                        sub.subjectNameUr,
                        sub.subjectNameAr,
                      );

                      return Card(
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      subName,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${sub.progressPercentage}%',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: sub.progressPercentage >= 50
                                          ? Colors.green
                                          : Colors.orange,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: (sub.progressPercentage / 100.0)
                                      .clamp(0.0, 1.0),
                                  minHeight: 6,
                                  backgroundColor: Colors.grey[200],
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    sub.progressPercentage >= 50
                                        ? Colors.green
                                        : Colors.orange,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (sub.hasTrackedLessons && sub.totalLessons > 0)
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${l10n.completedLessons}: ${sub.completedLessons}',
                                      style: const TextStyle(
                                          fontSize: 12, color: Colors.grey),
                                    ),
                                    Text(
                                      '${l10n.remainingLessons}: ${sub.remainingLessons}',
                                      style: const TextStyle(
                                          fontSize: 12, color: Colors.grey),
                                    ),
                                    Text(
                                      '${l10n.totalLessons}: ${sub.totalLessons}',
                                      style: const TextStyle(
                                          fontSize: 12, color: Colors.grey),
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
                    }),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
