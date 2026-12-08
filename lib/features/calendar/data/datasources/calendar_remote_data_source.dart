import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/academic_calendar_model.dart';
import '../models/academic_holiday_model.dart';
import '../../domain/entities/academic_holiday.dart';

abstract class CalendarRemoteDataSource {
  Future<AcademicCalendarModel> getCalendar();
  Stream<AcademicCalendarModel> streamCalendar();
  Future<void> saveWeeklyOffDays(List<int> offDays);
  Future<void> addHoliday(AcademicHoliday holiday);
  Future<void> updateHoliday(AcademicHoliday holiday);
  Future<void> deleteHoliday(String holidayId);
}

class CalendarRemoteDataSourceImpl implements CalendarRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth firebaseAuth;
  final String? Function() institutionIdResolver;

  CalendarRemoteDataSourceImpl({
    required this.firestore,
    FirebaseAuth? firebaseAuth,
    required this.institutionIdResolver,
  }) : firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  String _requireInstitutionId() {
    final institutionId = institutionIdResolver();
    if (institutionId == null || institutionId.trim().isEmpty) {
      debugPrint('[CalendarRemoteDataSource] _requireInstitutionId: institutionId is null or empty');
      throw StateError('Active institutionId is required for calendar operations');
    }
    return institutionId.trim();
  }

  DocumentReference<Map<String, dynamic>> _calendarDoc(String institutionId) {
    return firestore.collection('academicCalendar').doc(institutionId);
  }

  @override
  Future<AcademicCalendarModel> getCalendar() async {
    try {
      final institutionId = institutionIdResolver();
      if (institutionId == null || institutionId.trim().isEmpty) {
        debugPrint('[CalendarRemoteDataSource] getCalendar: No active institutionId found, returning empty model.');
        return AcademicCalendarModel.empty('');
      }
      final trimmedId = institutionId.trim();
      debugPrint('[CalendarRemoteDataSource] getCalendar: fetching /academicCalendar/$trimmedId');
      final doc = await _calendarDoc(trimmedId).get();
      if (!doc.exists) {
        debugPrint('[CalendarRemoteDataSource] getCalendar: document does not exist, returning empty model.');
        return AcademicCalendarModel.empty(trimmedId);
      }
      debugPrint('[CalendarRemoteDataSource] getCalendar: successfully fetched document.');
      return AcademicCalendarModel.fromFirestore(doc, trimmedId);
    } catch (e, stack) {
      debugPrint('[CalendarRemoteDataSource] getCalendar error: $e');
      if (e is FirebaseException) {
        debugPrint('[CalendarRemoteDataSource] FirebaseException: plugin=${e.plugin}, code=${e.code}, message=${e.message}');
      }
      debugPrint('[CalendarRemoteDataSource] StackTrace: $stack');
      rethrow;
    }
  }

  @override
  Stream<AcademicCalendarModel> streamCalendar() {
    final institutionId = institutionIdResolver();
    if (institutionId == null || institutionId.trim().isEmpty) {
      debugPrint('[CalendarRemoteDataSource] streamCalendar: No active institutionId, returning empty stream.');
      return Stream.value(AcademicCalendarModel.empty(''));
    }
    final trimmedId = institutionId.trim();
    debugPrint('[CalendarRemoteDataSource] streamCalendar: listening to /academicCalendar/$trimmedId');
    return _calendarDoc(trimmedId).snapshots().map((doc) {
      if (!doc.exists) {
        debugPrint('[CalendarRemoteDataSource] streamCalendar: document does not exist, returning empty.');
        return AcademicCalendarModel.empty(trimmedId);
      }
      debugPrint('[CalendarRemoteDataSource] streamCalendar: snapshot received with data.');
      return AcademicCalendarModel.fromFirestore(doc, trimmedId);
    }).handleError((err, stack) {
      debugPrint('[CalendarRemoteDataSource] streamCalendar error: $err');
      if (err is FirebaseException) {
        debugPrint('[CalendarRemoteDataSource] FirebaseException in stream: plugin=${err.plugin}, code=${err.code}, message=${err.message}');
      }
      debugPrint('[CalendarRemoteDataSource] Stream StackTrace: $stack');
      throw err;
    });
  }

  @override
  Future<void> saveWeeklyOffDays(List<int> offDays) async {
    final institutionId = _requireInstitutionId();
    final currentUserId = firebaseAuth.currentUser?.uid;
    final docRef = _calendarDoc(institutionId);
    final sortedOffDays = List<int>.from(offDays)..sort();

    debugPrint('[CalendarRemoteDataSource] saveWeeklyOffDays: $sortedOffDays for $institutionId (user: $currentUserId)');

    try {
      final snapshot = await docRef.get();
      if (!snapshot.exists) {
        debugPrint('[CalendarRemoteDataSource] saveWeeklyOffDays: creating new calendar document');
        await docRef.set({
          'institutionId': institutionId,
          'weeklyOffDays': sortedOffDays,
          'holidays': [],
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          if (currentUserId != null) 'updatedBy': currentUserId,
        });
      } else {
        debugPrint('[CalendarRemoteDataSource] saveWeeklyOffDays: updating existing calendar document');
        await docRef.update({
          'weeklyOffDays': sortedOffDays,
          'updatedAt': FieldValue.serverTimestamp(),
          if (currentUserId != null) 'updatedBy': currentUserId,
        });
      }
      debugPrint('[CalendarRemoteDataSource] saveWeeklyOffDays succeeded.');
    } catch (e, stack) {
      debugPrint('[CalendarRemoteDataSource] saveWeeklyOffDays error: $e');
      if (e is FirebaseException) {
        debugPrint('[CalendarRemoteDataSource] FirebaseException: plugin=${e.plugin}, code=${e.code}, message=${e.message}');
      }
      debugPrint('[CalendarRemoteDataSource] StackTrace: $stack');
      rethrow;
    }
  }

  @override
  Future<void> addHoliday(AcademicHoliday holiday) async {
    final institutionId = _requireInstitutionId();
    final currentUserId = firebaseAuth.currentUser?.uid;
    final docRef = _calendarDoc(institutionId);
    final holidayModel = AcademicHolidayModel.fromEntity(holiday);

    debugPrint('[CalendarRemoteDataSource] addHoliday: "${holiday.title}" for $institutionId');

    try {
      final snapshot = await docRef.get();
      if (!snapshot.exists) {
        debugPrint('[CalendarRemoteDataSource] addHoliday: creating new calendar document with holiday');
        await docRef.set({
          'institutionId': institutionId,
          'weeklyOffDays': [DateTime.friday],
          'holidays': [holidayModel.toMap()],
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          if (currentUserId != null) 'updatedBy': currentUserId,
        });
      } else {
        debugPrint('[CalendarRemoteDataSource] addHoliday: appending holiday to existing document');
        final existingHolidays = List<Map<String, dynamic>>.from(
          (snapshot.data()?['holidays'] as List<dynamic>? ?? []).map(
            (e) => Map<String, dynamic>.from(e as Map),
          ),
        );
        existingHolidays.add(holidayModel.toMap());
        await docRef.update({
          'holidays': existingHolidays,
          'updatedAt': FieldValue.serverTimestamp(),
          if (currentUserId != null) 'updatedBy': currentUserId,
        });
      }
      debugPrint('[CalendarRemoteDataSource] addHoliday succeeded.');
    } catch (e, stack) {
      debugPrint('[CalendarRemoteDataSource] addHoliday error: $e');
      if (e is FirebaseException) {
        debugPrint('[CalendarRemoteDataSource] FirebaseException: plugin=${e.plugin}, code=${e.code}, message=${e.message}');
      }
      debugPrint('[CalendarRemoteDataSource] StackTrace: $stack');
      rethrow;
    }
  }

  @override
  Future<void> updateHoliday(AcademicHoliday holiday) async {
    final institutionId = _requireInstitutionId();
    final currentUserId = firebaseAuth.currentUser?.uid;
    final docRef = _calendarDoc(institutionId);
    final holidayModel = AcademicHolidayModel.fromEntity(holiday);

    debugPrint('[CalendarRemoteDataSource] updateHoliday: "${holiday.title}" (id: ${holiday.id}) for $institutionId');

    try {
      final snapshot = await docRef.get();
      if (!snapshot.exists) {
        throw StateError('Calendar document does not exist.');
      }
      final existingHolidays = List<Map<String, dynamic>>.from(
        (snapshot.data()?['holidays'] as List<dynamic>? ?? []).map(
          (e) => Map<String, dynamic>.from(e as Map),
        ),
      );
      final index = existingHolidays.indexWhere((h) => h['id'] == holiday.id);
      if (index != -1) {
        existingHolidays[index] = holidayModel.toMap();
      } else {
        existingHolidays.add(holidayModel.toMap());
      }
      await docRef.update({
        'holidays': existingHolidays,
        'updatedAt': FieldValue.serverTimestamp(),
        if (currentUserId != null) 'updatedBy': currentUserId,
      });
      debugPrint('[CalendarRemoteDataSource] updateHoliday succeeded.');
    } catch (e, stack) {
      debugPrint('[CalendarRemoteDataSource] updateHoliday error: $e');
      if (e is FirebaseException) {
        debugPrint('[CalendarRemoteDataSource] FirebaseException: plugin=${e.plugin}, code=${e.code}, message=${e.message}');
      }
      debugPrint('[CalendarRemoteDataSource] StackTrace: $stack');
      rethrow;
    }
  }

  @override
  Future<void> deleteHoliday(String holidayId) async {
    final institutionId = _requireInstitutionId();
    final currentUserId = firebaseAuth.currentUser?.uid;
    final docRef = _calendarDoc(institutionId);

    debugPrint('[CalendarRemoteDataSource] deleteHoliday: id=$holidayId for $institutionId');

    try {
      final snapshot = await docRef.get();
      if (!snapshot.exists) return;
      final existingHolidays = List<Map<String, dynamic>>.from(
        (snapshot.data()?['holidays'] as List<dynamic>? ?? []).map(
          (e) => Map<String, dynamic>.from(e as Map),
        ),
      );
      existingHolidays.removeWhere((h) => h['id'] == holidayId);
      await docRef.update({
        'holidays': existingHolidays,
        'updatedAt': FieldValue.serverTimestamp(),
        if (currentUserId != null) 'updatedBy': currentUserId,
      });
      debugPrint('[CalendarRemoteDataSource] deleteHoliday succeeded.');
    } catch (e, stack) {
      debugPrint('[CalendarRemoteDataSource] deleteHoliday error: $e');
      if (e is FirebaseException) {
        debugPrint('[CalendarRemoteDataSource] FirebaseException: plugin=${e.plugin}, code=${e.code}, message=${e.message}');
      }
      debugPrint('[CalendarRemoteDataSource] StackTrace: $stack');
      rethrow;
    }
  }
}
