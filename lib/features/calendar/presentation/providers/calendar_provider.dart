import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../domain/entities/academic_calendar.dart';
import '../../domain/entities/academic_holiday.dart';
import '../../domain/repositories/calendar_repository.dart';

class CalendarProvider extends ChangeNotifier {
  final CalendarRepository repository;

  AcademicCalendar? _calendar;
  bool _isLoading = false;
  String? _error;
  StreamSubscription<AcademicCalendar>? _subscription;

  CalendarProvider({required this.repository});

  AcademicCalendar? get calendar => _calendar;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<int> get weeklyOffDays => _calendar?.weeklyOffDays ?? [DateTime.friday];
  List<AcademicHoliday> get holidays => _calendar?.holidays ?? [];

  String _formatErrorMessage(Object err) {
    if (err is FirebaseException) {
      final msg = err.message;
      if (msg != null && msg.trim().isNotEmpty) {
        return msg.trim();
      }
      return '[${err.plugin}/${err.code}]';
    }
    return err.toString();
  }

  void startListening() {
    _subscription?.cancel();
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _subscription = repository.streamCalendar().listen(
        (cal) {
          debugPrint('[CalendarProvider] streamCalendar emitted calendar for institution: ${cal.institutionId}, offDays: ${cal.weeklyOffDays}, holidays: ${cal.holidays.length}');
          _calendar = cal;
          _isLoading = false;
          _error = null;
          notifyListeners();
        },
        onError: (err, stackTrace) {
          debugPrint('[CalendarProvider] streamCalendar onError: $err');
          if (err is FirebaseException) {
            debugPrint('[CalendarProvider] FirebaseException: plugin=${err.plugin}, code=${err.code}, message=${err.message}');
          }
          debugPrint('[CalendarProvider] StackTrace: $stackTrace');
          _isLoading = false;
          _error = _formatErrorMessage(err);
          notifyListeners();
        },
      );
    } catch (e, stackTrace) {
      debugPrint('[CalendarProvider] startListening caught synchronous exception: $e');
      debugPrint('[CalendarProvider] StackTrace: $stackTrace');
      _isLoading = false;
      _error = _formatErrorMessage(e);
      notifyListeners();
    }
  }

  Future<void> loadCalendar() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('[CalendarProvider] loadCalendar invoked');
      _calendar = await repository.getCalendar();
      debugPrint('[CalendarProvider] loadCalendar succeeded: ${_calendar?.institutionId}');
    } catch (e, stackTrace) {
      debugPrint('[CalendarProvider] loadCalendar error: $e');
      if (e is FirebaseException) {
        debugPrint('[CalendarProvider] FirebaseException: plugin=${e.plugin}, code=${e.code}, message=${e.message}');
      }
      debugPrint('[CalendarProvider] StackTrace: $stackTrace');
      _error = _formatErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveWeeklyOffDays(List<int> offDays) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('[CalendarProvider] saveWeeklyOffDays invoked with: $offDays');
      await repository.saveWeeklyOffDays(offDays);
      debugPrint('[CalendarProvider] saveWeeklyOffDays succeeded');
      return true;
    } catch (e, stackTrace) {
      debugPrint('[CalendarProvider] saveWeeklyOffDays error: $e');
      if (e is FirebaseException) {
        debugPrint('[CalendarProvider] FirebaseException: plugin=${e.plugin}, code=${e.code}, message=${e.message}');
      }
      debugPrint('[CalendarProvider] StackTrace: $stackTrace');
      _error = _formatErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addHoliday(AcademicHoliday holiday) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('[CalendarProvider] addHoliday invoked with: ${holiday.title}');
      await repository.addHoliday(holiday);
      debugPrint('[CalendarProvider] addHoliday succeeded');
      return true;
    } catch (e, stackTrace) {
      debugPrint('[CalendarProvider] addHoliday error: $e');
      if (e is FirebaseException) {
        debugPrint('[CalendarProvider] FirebaseException: plugin=${e.plugin}, code=${e.code}, message=${e.message}');
      }
      debugPrint('[CalendarProvider] StackTrace: $stackTrace');
      _error = _formatErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateHoliday(AcademicHoliday holiday) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('[CalendarProvider] updateHoliday invoked with: ${holiday.title}');
      await repository.updateHoliday(holiday);
      debugPrint('[CalendarProvider] updateHoliday succeeded');
      return true;
    } catch (e, stackTrace) {
      debugPrint('[CalendarProvider] updateHoliday error: $e');
      if (e is FirebaseException) {
        debugPrint('[CalendarProvider] FirebaseException: plugin=${e.plugin}, code=${e.code}, message=${e.message}');
      }
      debugPrint('[CalendarProvider] StackTrace: $stackTrace');
      _error = _formatErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteHoliday(String holidayId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('[CalendarProvider] deleteHoliday invoked with: $holidayId');
      await repository.deleteHoliday(holidayId);
      debugPrint('[CalendarProvider] deleteHoliday succeeded');
      return true;
    } catch (e, stackTrace) {
      debugPrint('[CalendarProvider] deleteHoliday error: $e');
      if (e is FirebaseException) {
        debugPrint('[CalendarProvider] FirebaseException: plugin=${e.plugin}, code=${e.code}, message=${e.message}');
      }
      debugPrint('[CalendarProvider] StackTrace: $stackTrace');
      _error = _formatErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
