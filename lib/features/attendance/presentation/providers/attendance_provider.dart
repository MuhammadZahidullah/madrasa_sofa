import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/entities/attendance_sync_snapshot.dart';
import '../../domain/entities/smart_attendance_stats.dart';
import '../../domain/services/smart_attendance_calculator.dart';
import '../../domain/usecases/get_attendance_for_class_and_date.dart';
import '../../domain/usecases/get_attendance_for_class_and_date_range.dart';
import '../../domain/usecases/get_attendance_for_date.dart';
import '../../domain/usecases/get_attendance_for_student.dart';
import '../../domain/usecases/save_attendance_records.dart';
import '../../domain/usecases/stream_attendance_for_class_and_date.dart';
import '../../../calendar/domain/entities/academic_calendar.dart';
import '../../../calendar/domain/entities/academic_holiday.dart';
import '../../../calendar/domain/repositories/calendar_repository.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/domain/usecases/get_students_by_class_id.dart';
import '../../../teaching_assignments/domain/usecases/get_assignments_by_teacher.dart';

enum AttendanceDateBlockReason {
  none,
  futureDate,
  calendarNotLoaded,
  weeklyOffDay,
  holiday,
}

class AttendanceDateValidation {
  final bool isBlocked;
  final AttendanceDateBlockReason reason;
  final AcademicHoliday? holiday;
  final DateTime date;

  const AttendanceDateValidation({
    required this.isBlocked,
    required this.reason,
    this.holiday,
    required this.date,
  });

  const AttendanceDateValidation.valid(this.date)
      : isBlocked = false,
        reason = AttendanceDateBlockReason.none,
        holiday = null;

  const AttendanceDateValidation.blocked({
    required this.date,
    required this.reason,
    this.holiday,
  }) : isBlocked = true;
}

enum AttendanceReportTimeframe {
  daily,
  monthly,
  yearly,
}

class StudentAttendanceSummary {
  final Student student;
  final int presentCount;
  final int absentCount;
  final int leaveCount;
  final int notMarkedCount;
  final int totalRecordedDays;
  final int totalWorkingDays;

  /// Attendance Percentage = Present / (Present + Absent) * 100
  /// Returns null (N/A) when denominator is 0.
  final double? attendancePercentage;

  /// Recording Completeness = (Present + Absent + Leave) / Eligible Working Days * 100
  /// Returns null (N/A) when denominator is 0.
  final double? recordingCompleteness;

  /// Backward-compatible alias for attendancePercentage ?? 0.0
  final double percentage;

  /// Backward-compatible alias for attendancePercentage ?? 0.0
  final double markedPercentage;

  const StudentAttendanceSummary({
    required this.student,
    required this.presentCount,
    required this.absentCount,
    required this.leaveCount,
    this.notMarkedCount = 0,
    required this.totalRecordedDays,
    int? totalWorkingDays,
    this.attendancePercentage,
    this.recordingCompleteness,
    double? percentage,
    double? markedPercentage,
  })  : totalWorkingDays = totalWorkingDays ??
            (presentCount + absentCount + leaveCount + notMarkedCount),
        percentage = percentage ?? attendancePercentage ?? 0.0,
        markedPercentage = markedPercentage ?? attendancePercentage ?? percentage ?? 0.0;

  bool get isUnmarked => (presentCount + absentCount) == 0;
  bool get hasAttendanceRate => attendancePercentage != null;
  bool get hasCompletenessRate => recordingCompleteness != null;

  String get attendancePercentageDisplay =>
      attendancePercentage != null ? '${attendancePercentage!.toStringAsFixed(1)}%' : 'N/A';

  String get recordingCompletenessDisplay =>
      recordingCompleteness != null ? '${recordingCompleteness!.toStringAsFixed(1)}%' : 'N/A';

  /// Presence Coverage = Present / Total Eligible Working Days * 100
  /// Returns null (N/A) when totalWorkingDays is 0.
  double? get presenceCoverage {
    if (totalWorkingDays <= 0) return null;
    return double.parse(((presentCount / totalWorkingDays) * 100.0).clamp(0.0, 100.0).toStringAsFixed(1));
  }

  String get presenceCoverageDisplay =>
      presenceCoverage != null ? '${presenceCoverage!.toStringAsFixed(1)}%' : 'N/A';
}

class AttendanceProvider extends ChangeNotifier {
  final GetAssignmentsByTeacher _getAssignmentsByTeacher;
  final GetStudentsByClassId _getStudentsByClassId;
  final GetAttendanceForClassAndDate _getAttendanceForClassAndDate;
  final SaveAttendanceRecords _saveAttendanceRecords;
  final GetAttendanceForStudent? _getAttendanceForStudent;
  final GetAttendanceForDate? _getAttendanceForDate;
  final StreamAttendanceForClassAndDate? _streamAttendanceForClassAndDate;
  final GetAttendanceForClassAndDateRange? _getAttendanceForClassAndDateRange;
  final CalendarRepository? _calendarRepository;

  AcademicCalendar? _calendar;
  AcademicCalendar? get calendar => _calendar;

  ClassAttendanceStats? _classStats;
  ClassAttendanceStats? get classStats => _classStats;

  void setCalendar(AcademicCalendar? calendar) {
    _calendar = calendar;
    notifyListeners();
  }

  /// Resolves the academic calendar from repository safely.
  /// Returns null if retrieval fails (e.g. network/server failure), preventing
  /// premature assumption that a date is a working day.
  Future<AcademicCalendar?> resolveCalendarSafely() async {
    if (_calendar != null) return _calendar;
    if (_calendarRepository != null) {
      try {
        _calendar = await _calendarRepository!.getCalendar();
        return _calendar;
      } catch (e) {
        debugPrint('[AttendanceProvider] Failed to resolve calendar: $e');
        return null;
      }
    }
    return SmartAttendanceCalculator.defaultFallbackCalendar;
  }

  Future<AcademicCalendar> _resolveCalendar() async {
    final safe = await resolveCalendarSafely();
    return safe ?? SmartAttendanceCalculator.defaultFallbackCalendar;
  }

  Future<void> ensureCalendarLoaded() async {
    if (_calendar == null) {
      await resolveCalendarSafely();
      notifyListeners();
    }
  }

  /// Validates a [DateTime] against future dates, weekly off-days, and holidays/vacations.
  AttendanceDateValidation validateDate(DateTime date, {AcademicCalendar? calendar}) {
    final cal = calendar ?? _calendar;
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final today = SmartAttendanceCalculator.getPakistanTodayDate();

    // 1. Block attendance on future dates
    if (normalizedDate.isAfter(today)) {
      return AttendanceDateValidation.blocked(
        date: normalizedDate,
        reason: AttendanceDateBlockReason.futureDate,
      );
    }

    // 2. Block attendance if academic calendar is not resolved
    if (cal == null) {
      return AttendanceDateValidation.blocked(
        date: normalizedDate,
        reason: AttendanceDateBlockReason.calendarNotLoaded,
      );
    }

    // 3. Block attendance on weekly off-days
    if (cal.isWeeklyOffDay(normalizedDate)) {
      return AttendanceDateValidation.blocked(
        date: normalizedDate,
        reason: AttendanceDateBlockReason.weeklyOffDay,
      );
    }

    // 4. Block attendance during holidays and vacations
    final holiday = cal.getHolidayForDate(normalizedDate);
    if (holiday != null) {
      return AttendanceDateValidation.blocked(
        date: normalizedDate,
        reason: AttendanceDateBlockReason.holiday,
        holiday: holiday,
      );
    }

    return AttendanceDateValidation.valid(normalizedDate);
  }

  /// Validates a dateKey ('YYYY-MM-DD') against future dates, weekly off-days, and holidays/vacations.
  AttendanceDateValidation validateDateKey(String dateKey, {AcademicCalendar? calendar}) {
    final parsed = SmartAttendanceCalculator.parseDateKey(dateKey);
    if (parsed == null) {
      return AttendanceDateValidation.blocked(
        date: DateTime.now(),
        reason: AttendanceDateBlockReason.calendarNotLoaded,
      );
    }
    return validateDate(parsed, calendar: calendar);
  }

  /// Current selected date validation status.
  AttendanceDateValidation get currentDateValidation =>
      validateDateKey(_currentDateKey);

  /// Whether marking or saving attendance is blocked for the current selected date.
  bool get isCurrentDateBlocked => currentDateValidation.isBlocked;

  AttendanceSyncStatus _syncStatus = AttendanceSyncStatus.none;
  AttendanceSyncStatus get syncStatus => _syncStatus;

  String? _syncError;
  String? get syncError => _syncError;

  StreamSubscription<AttendanceSyncSnapshot>? _syncSubscription;

  AttendanceProvider({
    required GetAssignmentsByTeacher getAssignmentsByTeacher,
    required GetStudentsByClassId getStudentsByClassId,
    required GetAttendanceForClassAndDate getAttendanceForClassAndDate,
    required SaveAttendanceRecords saveAttendanceRecords,
    GetAttendanceForStudent? getAttendanceForStudent,
    GetAttendanceForDate? getAttendanceForDate,
    StreamAttendanceForClassAndDate? streamAttendanceForClassAndDate,
    GetAttendanceForClassAndDateRange? getAttendanceForClassAndDateRange,
    CalendarRepository? calendarRepository,
    AcademicCalendar? initialCalendar,
  })  : _getAssignmentsByTeacher = getAssignmentsByTeacher,
        _getStudentsByClassId = getStudentsByClassId,
        _getAttendanceForClassAndDate = getAttendanceForClassAndDate,
        _saveAttendanceRecords = saveAttendanceRecords,
        _getAttendanceForStudent = getAttendanceForStudent,
        _getAttendanceForDate = getAttendanceForDate,
        _streamAttendanceForClassAndDate = streamAttendanceForClassAndDate,
        _getAttendanceForClassAndDateRange = getAttendanceForClassAndDateRange,
        _calendarRepository = calendarRepository,
        _calendar = initialCalendar;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String? _error;
  String? get error => _error;

  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  // Student-specific attendance state
  List<Attendance> _studentAttendance = [];
  List<Attendance> get studentAttendance => _studentAttendance;

  bool _isLoadingStudentAttendance = false;
  bool get isLoadingStudentAttendance => _isLoadingStudentAttendance;

  String? _studentAttendanceError;
  String? get studentAttendanceError => _studentAttendanceError;

  int get studentPresentCount => _studentAttendance
      .where((a) => a.status == AttendanceStatus.present)
      .length;

  int get studentAbsentCount => _studentAttendance
      .where((a) => a.status == AttendanceStatus.absent)
      .length;

  int get studentLeaveCount => _studentAttendance
      .where((a) => a.status == AttendanceStatus.leave)
      .length;

  int get studentTotalDaysCount => _studentAttendance.length;

  double get studentAttendancePercentage => studentTotalDaysCount > 0
      ? (studentPresentCount / studentTotalDaysCount) * 100.0
      : 0.0;

  // Today's attendance state (for Admin Dashboard)
  List<Attendance> _todayAttendance = [];
  List<Attendance> get todayAttendance => _todayAttendance;

  bool _isLoadingTodayAttendance = false;
  bool get isLoadingTodayAttendance => _isLoadingTodayAttendance;

  String? _todayAttendanceError;
  String? get todayAttendanceError => _todayAttendanceError;

  List<Student> _todayActiveStudents = [];
  List<Student> get todayActiveStudents => _todayActiveStudents;

  int get todayPresentCount {
    if (_todayActiveStudents.isEmpty) {
      return _todayAttendance
          .where((a) => a.status == AttendanceStatus.present)
          .length;
    }
    final activeIds = _todayActiveStudents.map((s) => s.id).toSet();
    return _todayAttendance
        .where((a) =>
            activeIds.contains(a.studentId) &&
            a.status == AttendanceStatus.present)
        .length;
  }

  int get todayAbsentCount {
    if (_todayActiveStudents.isEmpty) {
      return _todayAttendance
          .where((a) => a.status == AttendanceStatus.absent)
          .length;
    }
    final activeIds = _todayActiveStudents.map((s) => s.id).toSet();
    return _todayAttendance
        .where((a) =>
            activeIds.contains(a.studentId) &&
            a.status == AttendanceStatus.absent)
        .length;
  }

  int get todayLeaveCount {
    if (_todayActiveStudents.isEmpty) {
      return _todayAttendance
          .where((a) => a.status == AttendanceStatus.leave)
          .length;
    }
    final activeIds = _todayActiveStudents.map((s) => s.id).toSet();
    return _todayAttendance
        .where((a) =>
            activeIds.contains(a.studentId) &&
            a.status == AttendanceStatus.leave)
        .length;
  }

  int get todayTotalCount => _todayAttendance.length;

  /// Calculates overall attendance percentage as:
  /// totalPresent / totalEligibleActiveStudents * 100
  /// where totalEligibleActiveStudents = totalActiveEnrolled - totalLeave.
  /// Absent and unmarked students are treated as not present.
  /// Returns null if no attendance has been marked today or if there are no eligible active students.
  double? get todayAttendancePercentage {
    if (_todayAttendance.isEmpty) return null;

    final uniqueActiveStudents = {
      for (final s in _todayActiveStudents) s.id: s
    };

    if (uniqueActiveStudents.isEmpty) {
      final denominator = todayPresentCount + todayAbsentCount;
      if (denominator == 0) return null;
      final pct = (todayPresentCount / denominator) * 100.0;
      return double.parse(pct.toStringAsFixed(1));
    }

    final Map<String, AttendanceStatus> todayStatusMap = {};
    for (final record in _todayAttendance) {
      if (uniqueActiveStudents.containsKey(record.studentId)) {
        todayStatusMap[record.studentId] = record.status;
      }
    }

    int present = 0;
    int leave = 0;

    for (final student in uniqueActiveStudents.values) {
      final status = todayStatusMap[student.id];
      if (status == AttendanceStatus.present) {
        present++;
      } else if (status == AttendanceStatus.leave) {
        leave++;
      }
    }

    final eligible = uniqueActiveStudents.length - leave;
    if (eligible <= 0) return null;

    final pct = (present / eligible) * 100.0;
    return double.parse(pct.toStringAsFixed(1));
  }

  List<String> _authorizedClassIds = [];
  List<String> get authorizedClassIds => _authorizedClassIds;

  String? _selectedClassId;
  String? get selectedClassId => _selectedClassId;

  String _currentDateKey = getPakistanTodayDateKey();
  String get currentDateKey => _currentDateKey;

  List<Student> _students = [];
  List<Student> get students => _students;

  // Maps studentId to the selected status (null means unmarked)
  Map<String, AttendanceStatus?> _attendanceState = {};
  Map<String, AttendanceStatus?> get attendanceState => _attendanceState;

  // Stores originally loaded attendance records to preserve createdAt and ID
  Map<String, Attendance> _existingRecords = {};

  List<Student> get presentStudents => _students
      .where((s) => _attendanceState[s.id] == AttendanceStatus.present)
      .toList();

  List<Student> get absentStudents => _students
      .where((s) => _attendanceState[s.id] == AttendanceStatus.absent)
      .toList();

  List<Student> get leaveStudents => _students
      .where((s) => _attendanceState[s.id] == AttendanceStatus.leave)
      .toList();

  List<Student> get unmarkedStudents => _students
      .where((s) => _attendanceState[s.id] == null)
      .toList();

  int get totalStudentsCount => _students.length;
  int get presentCount => presentStudents.length;
  int get absentCount => absentStudents.length;
  int get leaveCount => leaveStudents.length;
  int get unmarkedCount => unmarkedStudents.length;

  double get attendancePercentage =>
      totalStudentsCount > 0 ? (presentCount / totalStudentsCount) * 100.0 : 0.0;

  /// Returns the current date key (YYYY-MM-DD) in Pakistan Standard Time (PKT: UTC+5).
  static String getPakistanTodayDateKey() {
    final pktNow = DateTime.now().toUtc().add(const Duration(hours: 5));
    return '${pktNow.year}-${pktNow.month.toString().padLeft(2, '0')}-${pktNow.day.toString().padLeft(2, '0')}';
  }

  Future<void> initForTeacher(String teacherId) async {
    debugPrint('=== DEBUG LOG: ATTENDANCE PROVIDER ===');
    debugPrint('ATTENDANCE PROVIDER: teacherId passed to initForTeacher: $teacherId');
    if (teacherId.isEmpty) {
      _error = 'Teacher ID cannot be empty';
      notifyListeners();
      return;
    }

    final bool hasExisting = _authorizedClassIds.isNotEmpty;
    if (!hasExisting) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final assignments = await _getAssignmentsByTeacher.execute(teacherId);
      
      // Deduplicate active assignments by classId
      _authorizedClassIds = assignments
          .where((a) => a.isActive)
          .map((a) => a.classId)
          .toSet()
          .toList();
      _error = null;
    } catch (e) {
      if (!hasExisting) {
        _error = e.toString().replaceAll('Exception: ', '');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectClass(String classId, [String? dateKey]) async {
    _selectedClassId = classId;
    if (dateKey != null) {
      _currentDateKey = dateKey;
    }

    _isLoading = true;
    _hasLoaded = false;
    _error = null;
    notifyListeners();

    try {
      // Load all students for the specific class and filter by active status
      final classStudents = await _getStudentsByClassId.execute(classId);
      _students = classStudents.where((s) => s.isActive).toList();

      // Load existing attendance for class and date
      final attendanceRecords = await _getAttendanceForClassAndDate.execute(classId, _currentDateKey);
      
      _existingRecords = {
        for (var record in attendanceRecords) record.studentId: record
      };

      // Initialize state for each student
      _attendanceState = {};
      for (var student in _students) {
        if (_existingRecords.containsKey(student.id)) {
          _attendanceState[student.id] = _existingRecords[student.id]!.status;
        } else {
          _attendanceState[student.id] = null; // Unmarked
        }
      }

      _hasLoaded = true;
      final effectiveCalendar = await _resolveCalendar();
      _buildDailySummaries(effectiveCalendar);
      _initSyncListener(classId, _currentDateKey);
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _initSyncListener(String classId, String dateKey) {
    _syncSubscription?.cancel();
    _syncStatus = AttendanceSyncStatus.none;
    _syncError = null;

    if (_streamAttendanceForClassAndDate != null) {
      _syncSubscription = _streamAttendanceForClassAndDate!
          .execute(classId, dateKey)
          .listen(
        (snapshot) {
          if (snapshot.hasPendingWrites) {
            _syncStatus = AttendanceSyncStatus.pendingSync;
          } else if (!snapshot.isFromCache) {
            _syncStatus = AttendanceSyncStatus.synced;
          }
          _syncError = null;
          notifyListeners();
        },
        onError: (err) {
          _syncStatus = AttendanceSyncStatus.error;
          _syncError = err.toString().replaceAll('Exception: ', '');
          notifyListeners();
        },
      );
    }
  }

  void setStudentStatus(String studentId, AttendanceStatus status) {
    if (isCurrentDateBlocked) {
      debugPrint('[AttendanceProvider] setStudentStatus blocked: $_currentDateKey is a non-working day or future date.');
      return;
    }
    if (_attendanceState.containsKey(studentId)) {
      _attendanceState[studentId] = status;
      notifyListeners();
    }
  }

  Future<bool> saveAttendance(String teacherId) async {
    if (_isSaving) return false;

    if (_selectedClassId == null) {
      _error = 'No class selected';
      notifyListeners();
      return false;
    }

    if (teacherId.isEmpty) {
      _error = 'Teacher ID is required to save attendance';
      notifyListeners();
      return false;
    }

    // Requirement 8: Ensure calendar is resolved before permitting saving
    if (_calendar == null) {
      final resolved = await resolveCalendarSafely();
      if (resolved == null) {
        _error = 'Academic calendar is not resolved. Attendance cannot be saved.';
        notifyListeners();
        return false;
      }
    }

    // Requirement 2, 3, 6: Validate date against future dates, weekly off-days, and holidays/vacations
    final validation = validateDateKey(_currentDateKey);
    if (validation.isBlocked) {
      switch (validation.reason) {
        case AttendanceDateBlockReason.futureDate:
          _error = 'Attendance cannot be marked for future dates';
          break;
        case AttendanceDateBlockReason.weeklyOffDay:
          _error = 'Attendance cannot be marked on weekly off-days';
          break;
        case AttendanceDateBlockReason.holiday:
          final title = validation.holiday?.title ?? '';
          _error = title.isNotEmpty
              ? 'Attendance cannot be marked during holiday/vacation: $title'
              : 'Attendance cannot be marked during holidays or vacations';
          break;
        case AttendanceDateBlockReason.calendarNotLoaded:
          _error = 'Academic calendar is not resolved. Attendance cannot be saved.';
          break;
        case AttendanceDateBlockReason.none:
          break;
      }
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      List<Attendance> recordsToSave = [];
      final now = DateTime.now();

      _attendanceState.forEach((studentId, status) {
        if (status != null) {
          if (_existingRecords.containsKey(studentId)) {
            final existing = _existingRecords[studentId]!;
            recordsToSave.add(existing.copyWith(
              teacherId: teacherId,
              status: status,
              // Keep original createdAt, but update updatedAt
              updatedAt: now,
            ));
          } else {
            // New record
            recordsToSave.add(Attendance(
              id: Attendance.generateId(
                classId: _selectedClassId!,
                studentId: studentId,
                dateKey: _currentDateKey,
              ),
              studentId: studentId,
              classId: _selectedClassId!,
              teacherId: teacherId,
              dateKey: _currentDateKey,
              status: status,
              createdAt: now,
              updatedAt: now,
            ));
          }
        }
      });

      if (recordsToSave.isNotEmpty) {
        _syncStatus = AttendanceSyncStatus.pendingSync;
        notifyListeners();

        await _saveAttendanceRecords.execute(recordsToSave);
        
        // Update existing records so subsequent saves in the same session don't overwrite createdAt
        for (var record in recordsToSave) {
          _existingRecords[record.studentId] = record;
        }

        // Keep in-memory today attendance updated without triggering a network-dependent refresh
        if (_currentDateKey == getPakistanTodayDateKey() && _todayAttendance.isNotEmpty) {
          final updatedMap = {for (var r in recordsToSave) r.studentId: r};
          _todayAttendance = [
            for (var existing in _todayAttendance)
              updatedMap.containsKey(existing.studentId)
                  ? updatedMap[existing.studentId]!
                  : existing,
            ...recordsToSave.where(
              (r) => !_todayAttendance.any((existing) => existing.studentId == r.studentId),
            ),
          ];
        }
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

  Future<void> changeDate(String dateKey) async {
    _currentDateKey = dateKey;
    if (_selectedClassId != null) {
      await selectClass(_selectedClassId!, dateKey);
    } else {
      notifyListeners();
    }
  }

  void clearSelection() {
    _syncSubscription?.cancel();
    _syncStatus = AttendanceSyncStatus.none;
    _syncError = null;
    _selectedClassId = null;
    _currentDateKey = getPakistanTodayDateKey();
    _students = [];
    _attendanceState = {};
    _existingRecords = {};
    _hasLoaded = false;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _syncSubscription?.cancel();
    super.dispose();
  }

  /// Fetches persistent Firestore attendance records for a specific student.
  Future<void> fetchAttendanceForStudent(String studentId) async {
    if (_getAttendanceForStudent == null) {
      _studentAttendanceError = 'GetAttendanceForStudent not configured';
      notifyListeners();
      return;
    }

    _isLoadingStudentAttendance = true;
    _studentAttendanceError = null;
    notifyListeners();

    try {
      _studentAttendance = await _getAttendanceForStudent!.execute(studentId);
    } catch (e) {
      _studentAttendanceError = e.toString();
    } finally {
      _isLoadingStudentAttendance = false;
      notifyListeners();
    }
  }

  List<String>? _trackedClassIds;

  /// Fetches persistent Firestore attendance records for today (or specified [dateKey]) across all active classes for Admin.
  /// Reuses [GetAttendanceForClassAndDate] across [classIds] to guarantee matching the working class attendance query logic.
  Future<void> fetchTodayAttendance({
    List<String>? classIds,
    String? dateKey,
    List<Student>? activeStudents,
  }) async {
    final key = dateKey ?? getPakistanTodayDateKey();
    if (classIds != null && classIds.isNotEmpty) {
      _trackedClassIds = classIds;
    }
    if (activeStudents != null) {
      _todayActiveStudents = activeStudents;
    }

    _isLoadingTodayAttendance = true;
    _todayAttendanceError = null;
    notifyListeners();

    try {
      final targetClassIds = classIds ?? _trackedClassIds;
      if (targetClassIds != null && targetClassIds.isNotEmpty) {
        // If activeStudents was not supplied, load them for target classes if currently empty
        if (_todayActiveStudents.isEmpty) {
          final studentLists = await Future.wait(
            targetClassIds.map((cId) => _getStudentsByClassId.execute(cId)),
          );
          final List<Student> combinedStudents = [];
          for (final list in studentLists) {
            combinedStudents.addAll(list.where((s) => s.isActive));
          }
          _todayActiveStudents = combinedStudents;
        }

        // Reuse working class-level query logic across all classes in parallel
        final results = await Future.wait(
          targetClassIds.map((cId) => _getAttendanceForClassAndDate.execute(cId, key)),
        );
        final List<Attendance> combined = [];
        for (final list in results) {
          combined.addAll(list);
        }
        _todayAttendance = combined;
      } else if (_getAttendanceForDate != null) {
        _todayAttendance = await _getAttendanceForDate!.execute(key);
      } else {
        _todayAttendance = [];
      }
    } catch (e) {
      _todayAttendanceError = e.toString();
    } finally {
      _isLoadingTodayAttendance = false;
      notifyListeners();
    }
  }

  // ==========================================
  // Attendance Reports State & Logic
  // ==========================================
  AttendanceReportTimeframe _reportTimeframe = AttendanceReportTimeframe.daily;
  AttendanceReportTimeframe get reportTimeframe => _reportTimeframe;

  int _reportYear = DateTime.now().year;
  int get reportYear => _reportYear;

  int _reportMonth = DateTime.now().month;
  int get reportMonth => _reportMonth;

  List<Attendance> _reportRecords = [];
  List<Attendance> get reportRecords => _reportRecords;

  List<StudentAttendanceSummary> _reportSummaries = [];
  List<StudentAttendanceSummary> get reportSummaries => _reportSummaries;

  String _reportSearchQuery = '';
  String get reportSearchQuery => _reportSearchQuery;

  // false = highest attendance percentage first (default); true = lowest first
  bool _reportSortAscending = false;
  bool get reportSortAscending => _reportSortAscending;

  bool _isLoadingReport = false;
  bool get isLoadingReport => _isLoadingReport;

  String? _reportError;
  String? get reportError => _reportError;

  int get reportTotalPresent =>
      _reportSummaries.fold(0, (sum, s) => sum + s.presentCount);

  int get reportTotalAbsent =>
      _reportSummaries.fold(0, (sum, s) => sum + s.absentCount);

  int get reportTotalLeave =>
      _reportSummaries.fold(0, (sum, s) => sum + s.leaveCount);

  int get reportTotalNotMarked =>
      _reportSummaries.fold(0, (sum, s) => sum + s.notMarkedCount);

  int get reportTotalWorkingDays =>
      _classStats?.workingDaysCount ?? reportTotalSessions;

  int get reportTotalSessions {
    if (_reportTimeframe == AttendanceReportTimeframe.daily) {
      return _attendanceState.values.any((s) => s != null) ? 1 : 0;
    }
    return _classStats?.workingDaysCount ??
        _reportRecords.map((r) => r.dateKey).toSet().length;
  }

  double? get reportClassAttendancePercentage {
    if (_reportTimeframe == AttendanceReportTimeframe.daily) {
      final totalMarked = presentCount + absentCount;
      if (totalMarked <= 0) return null;
      final pct = (presentCount / totalMarked) * 100.0;
      return double.parse(pct.toStringAsFixed(1));
    }
    return _classStats?.overallAttendancePercentage;
  }

  double? get reportClassRecordingCompleteness {
    if (_reportTimeframe == AttendanceReportTimeframe.daily) {
      final totalRecorded = presentCount + absentCount + leaveCount;
      final totalWorking = totalRecorded + unmarkedCount;
      if (totalWorking <= 0) return null;
      final pct = (totalRecorded / totalWorking) * 100.0;
      return double.parse(pct.clamp(0.0, 100.0).toStringAsFixed(1));
    }
    return _classStats?.overallRecordingCompleteness;
  }

  double get reportClassPercentage {
    return reportClassAttendancePercentage ?? 0.0;
  }

  List<StudentAttendanceSummary> get filteredAndSortedSummaries {
    var list = List<StudentAttendanceSummary>.from(_reportSummaries);

    if (_reportSearchQuery.trim().isNotEmpty) {
      final q = _reportSearchQuery.trim().toLowerCase();
      list = list.where((item) {
        final name = item.student.name.toLowerCase();
        final roll = item.student.rollNumber.toLowerCase();
        final father = item.student.fatherName.toLowerCase();
        return name.contains(q) || roll.contains(q) || father.contains(q);
      }).toList();
    }

    list.sort((a, b) {
      int cmp;
      if (_reportSortAscending) {
        // Lowest attendance first
        cmp = a.percentage.compareTo(b.percentage);
      } else {
        // Highest attendance first (default)
        cmp = b.percentage.compareTo(a.percentage);
      }
      if (cmp == 0) {
        cmp = a.student.rollNumber.compareTo(b.student.rollNumber);
      }
      if (cmp == 0) {
        cmp = a.student.name.compareTo(b.student.name);
      }
      return cmp;
    });

    return list;
  }

  void setReportTimeframe(AttendanceReportTimeframe timeframe) {
    if (_reportTimeframe == timeframe) return;
    _reportTimeframe = timeframe;
    loadReportData();
  }

  void setReportMonth(int year, int month) {
    _reportYear = year;
    _reportMonth = month;
    loadReportData();
  }

  void setReportYear(int year) {
    _reportYear = year;
    loadReportData();
  }

  void setReportSearchQuery(String query) {
    _reportSearchQuery = query;
    notifyListeners();
  }

  void toggleReportSortOrder() {
    _reportSortAscending = !_reportSortAscending;
    notifyListeners();
  }

  void _buildDailySummaries([AcademicCalendar? calendar]) {
    final cal = calendar ?? _calendar ?? SmartAttendanceCalculator.defaultFallbackCalendar;
    final date = DateTime.tryParse(_currentDateKey) ??
        SmartAttendanceCalculator.getPakistanTodayDate();
    final today = SmartAttendanceCalculator.getPakistanTodayDate();
    final isPastOrToday = !date.isAfter(today);
    final isWorkDay = cal.isWorkingDay(date);

    _reportSummaries = _students.map((student) {
      final status = _attendanceState[student.id];
      final studentEnrollment = DateTime(
        student.createdAt.year,
        student.createdAt.month,
        student.createdAt.day,
      );
      final isEnrolled = !date.isBefore(studentEnrollment);

      final int p = status == AttendanceStatus.present ? 1 : 0;
      final int a = status == AttendanceStatus.absent ? 1 : 0;
      final int l = status == AttendanceStatus.leave ? 1 : 0;

      // Unmarked only counts on past or current working days after enrollment
      final int nm = (status == null && isPastOrToday && isWorkDay && isEnrolled) ? 1 : 0;

      final int totalRecorded = p + a + l;
      final int totalWorking = p + a + l + nm;

      // Attendance percentage: Present / (Present + Absent) * 100
      // Null (N/A) if (Present + Absent) == 0
      final double? attPct = (p + a) > 0
          ? double.parse(((p / (p + a)) * 100.0).toStringAsFixed(1))
          : null;

      // Recording completeness: (Present + Absent + Leave) / Eligible Working Days * 100
      final double? compPct = totalWorking > 0
          ? double.parse(((totalRecorded / totalWorking) * 100.0).clamp(0.0, 100.0).toStringAsFixed(1))
          : null;

      return StudentAttendanceSummary(
        student: student,
        presentCount: p,
        absentCount: a,
        leaveCount: l,
        notMarkedCount: nm,
        totalRecordedDays: totalRecorded,
        totalWorkingDays: totalWorking,
        attendancePercentage: attPct,
        recordingCompleteness: compPct,
        percentage: attPct ?? 0.0,
        markedPercentage: attPct ?? 0.0,
      );
    }).toList();
  }

  void _buildRangeSummaries([AcademicCalendar? calendar]) {
    final cal = calendar ?? _calendar ?? SmartAttendanceCalculator.defaultFallbackCalendar;
    final DateTime startDate;
    final DateTime endDate;

    if (_reportTimeframe == AttendanceReportTimeframe.monthly) {
      startDate = DateTime(_reportYear, _reportMonth, 1);
      final lastDay = DateTime(_reportYear, _reportMonth + 1, 0).day;
      endDate = DateTime(_reportYear, _reportMonth, lastDay);
    } else {
      startDate = DateTime(_reportYear, 1, 1);
      endDate = DateTime(_reportYear, 12, 31);
    }

    _classStats = SmartAttendanceCalculator.calculateClassStats(
      classId: _selectedClassId ?? '',
      startDate: startDate,
      endDate: endDate,
      students: _students,
      records: _reportRecords,
      calendar: cal,
    );

    _reportSummaries = _classStats!.studentStats.map((stats) {
      return StudentAttendanceSummary(
        student: stats.student,
        presentCount: stats.presentCount,
        absentCount: stats.absentCount,
        leaveCount: stats.leaveCount,
        notMarkedCount: stats.notMarkedCount,
        totalRecordedDays: stats.totalRecordedDays,
        totalWorkingDays: stats.totalWorkingDays,
        attendancePercentage: stats.attendancePercentage,
        recordingCompleteness: stats.recordingCompleteness,
        percentage: stats.attendancePercentage ?? 0.0,
        markedPercentage: stats.attendancePercentage ?? 0.0,
      );
    }).toList();
  }

  Future<void> loadReportData({
    String? classId,
    AttendanceReportTimeframe? timeframe,
    int? year,
    int? month,
    String? dateKey,
    AcademicCalendar? calendar,
  }) async {
    final targetClassId = classId ?? _selectedClassId;
    if (targetClassId == null) return;
    if (timeframe != null) _reportTimeframe = timeframe;
    if (year != null) _reportYear = year;
    if (month != null) _reportMonth = month;
    if (calendar != null) _calendar = calendar;

    _isLoadingReport = true;
    _reportError = null;
    notifyListeners();

    try {
      final effectiveCalendar = await _resolveCalendar();

      // Ensure active students for this class are loaded
      if (_students.isEmpty || _selectedClassId != targetClassId) {
        final classStudents = await _getStudentsByClassId.execute(targetClassId);
        _students = classStudents.where((s) => s.isActive).toList();
      }

      if (_reportTimeframe == AttendanceReportTimeframe.daily) {
        final key = dateKey ?? _currentDateKey;
        await selectClass(targetClassId, key);
        _buildDailySummaries(effectiveCalendar);
      } else {
        final String startKey;
        final String endKey;
        if (_reportTimeframe == AttendanceReportTimeframe.monthly) {
          final lastDay = DateTime(_reportYear, _reportMonth + 1, 0).day;
          startKey = '$_reportYear-${_reportMonth.toString().padLeft(2, '0')}-01';
          endKey = '$_reportYear-${_reportMonth.toString().padLeft(2, '0')}-${lastDay.toString().padLeft(2, '0')}';
        } else {
          startKey = '$_reportYear-01-01';
          endKey = '$_reportYear-12-31';
        }

        if (_getAttendanceForClassAndDateRange != null) {
          _reportRecords = await _getAttendanceForClassAndDateRange!.execute(
            targetClassId,
            startKey,
            endKey,
          );
        } else {
          _reportRecords = [];
        }

        _buildRangeSummaries(effectiveCalendar);
      }
    } catch (e) {
      _reportError = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingReport = false;
      notifyListeners();
    }
  }
}
