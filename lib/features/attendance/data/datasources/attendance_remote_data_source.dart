import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/entities/attendance_sync_snapshot.dart';
import '../models/attendance_model.dart';

abstract class AttendanceRemoteDataSource {
  Future<List<AttendanceModel>> getAttendanceForClassAndDate(String classId, String dateKey);
  Stream<AttendanceSyncSnapshot> streamAttendanceForClassAndDate(String classId, String dateKey);
  Future<List<AttendanceModel>> getAttendanceForStudent(String studentId);
  Future<List<AttendanceModel>> getAttendanceForDate(String dateKey);
  Future<bool> saveAttendanceRecords(List<AttendanceModel> records);
  Future<List<AttendanceModel>> getAttendanceForClassAndDateRange(
    String classId,
    String startDateKey,
    String endDateKey,
  );

  /// Like [getAttendanceForClassAndDateRange] but reads from the server only
  /// and throws on any failure (permission, network, timeout), so callers can
  /// tell "no records" apart from "could not load". Used by PDF reports.
  Future<List<AttendanceModel>> getAttendanceForClassAndDateRangeStrict(
    String classId,
    String startDateKey,
    String endDateKey,
  );
}

class AttendanceRemoteDataSourceImpl implements AttendanceRemoteDataSource {
  final FirebaseFirestore firestore;
  final String collectionPath = 'attendance';
  final String? Function()? institutionIdResolver;

  AttendanceRemoteDataSourceImpl({
    required this.firestore,
    this.institutionIdResolver,
  });

  String _requireInstitutionId() {
    final id = institutionIdResolver != null ? institutionIdResolver!() : null;
    if (id == null || id.trim().isEmpty) {
      throw StateError('Missing institution context');
    }
    return id.trim();
  }

  @override
  Future<List<AttendanceModel>> getAttendanceForDate(String dateKey) async {
    final instId = _requireInstitutionId();
    try {
      final snapshot = await firestore
          .collection(collectionPath)
          .where('institutionId', isEqualTo: instId)
          .where('dateKey', isEqualTo: dateKey)
          .get();

      return snapshot.docs
          .map((doc) => AttendanceModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      if (e is StateError) rethrow;
      throw Exception('Failed to fetch attendance for date: $e');
    }
  }

  @override
  Future<List<AttendanceModel>> getAttendanceForClassAndDate(String classId, String dateKey) async {
    final instId = _requireInstitutionId();
    final query = firestore
        .collection(collectionPath)
        .where('institutionId', isEqualTo: instId)
        .where('classId', isEqualTo: classId)
        .where('dateKey', isEqualTo: dateKey);

    // 1. Try cache first for immediate offline rendering
    try {
      final cacheSnapshot = await query.get(const GetOptions(source: Source.cache));
      if (cacheSnapshot.docs.isNotEmpty) {
        return cacheSnapshot.docs
            .map((doc) => AttendanceModel.fromFirestore(doc))
            .toList();
      }
    } catch (_) {
      // Not in cache, proceed to server
    }

    try {
      final snapshot = await query.get().timeout(const Duration(seconds: 3));
      return snapshot.docs
          .map((doc) => AttendanceModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      if (e is StateError) rethrow;
      // Fallback to cache if available
      try {
        final fallback = await query.get(const GetOptions(source: Source.cache));
        return fallback.docs
            .map((doc) => AttendanceModel.fromFirestore(doc))
            .toList();
      } catch (_) {}

      // In offline mode with no cached attendance for this date yet,
      // return an empty list so students appear unmarked and ready to mark.
      return [];
    }
  }

  @override
  Stream<AttendanceSyncSnapshot> streamAttendanceForClassAndDate(
    String classId,
    String dateKey,
  ) {
    final instId = _requireInstitutionId();
    return firestore
        .collection(collectionPath)
        .where('institutionId', isEqualTo: instId)
        .where('classId', isEqualTo: classId)
        .where('dateKey', isEqualTo: dateKey)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
      final records = snapshot.docs
          .map((doc) => AttendanceModel.fromFirestore(doc))
          .toList();
      return AttendanceSyncSnapshot(
        records: records,
        hasPendingWrites: snapshot.metadata.hasPendingWrites,
        isFromCache: snapshot.metadata.isFromCache,
      );
    });
  }

  @override
  Future<List<AttendanceModel>> getAttendanceForStudent(String studentId) async {
    final instId = _requireInstitutionId();
    try {
      final snapshot = await firestore
          .collection(collectionPath)
          .where('institutionId', isEqualTo: instId)
          .where('studentId', isEqualTo: studentId)
          .get();

      final records = snapshot.docs
          .map((doc) => AttendanceModel.fromFirestore(doc))
          .toList();
      records.sort((a, b) => b.dateKey.compareTo(a.dateKey));
      return records;
    } catch (e) {
      if (e is StateError) rethrow;
      throw Exception('Failed to fetch attendance for student: $e');
    }
  }

  @override
  Future<bool> saveAttendanceRecords(List<AttendanceModel> records) async {
    if (records.isEmpty) return true;
    final instId = _requireInstitutionId();

    try {
      final batch = firestore.batch();
      final collection = firestore.collection(collectionPath);

      for (var record in records) {
        final deterministicId = Attendance.generateId(
          classId: record.classId,
          studentId: record.studentId,
          dateKey: record.dateKey,
        );
        
        final docRef = collection.doc(deterministicId);
        
        final updatedEntity = record.copyWith(
          id: deterministicId,
          institutionId: instId,
          updatedAt: DateTime.now(),
        );
        final updatedModel = AttendanceModel.fromEntity(updatedEntity);
        
        batch.set(docRef, updatedModel.toFirestore(), SetOptions(merge: true));
      }

      try {
        // In Cloud Firestore SDK, batch.commit() waits indefinitely for server
        // acknowledgment when offline, even though mutations are persisted
        // immediately to the local offline cache.
        // We use a timeout so offline writes complete locally without leaving
        // the UI in a perpetual loading state.
        await batch.commit().timeout(const Duration(seconds: 2));
      } on TimeoutException {
        // Writes are queued in Firestore's local persistence cache and will synchronize
        // when network connectivity is restored.
      }
      return true;
    } catch (e) {
      if (e is StateError) rethrow;
      throw Exception('Failed to save attendance records: $e');
    }
  }

  @override
  Future<List<AttendanceModel>> getAttendanceForClassAndDateRange(
    String classId,
    String startDateKey,
    String endDateKey,
  ) async {
    final instId = _requireInstitutionId();
    final rangeQuery = firestore
        .collection(collectionPath)
        .where('institutionId', isEqualTo: instId)
        .where('classId', isEqualTo: classId)
        .where('dateKey', isGreaterThanOrEqualTo: startDateKey)
        .where('dateKey', isLessThanOrEqualTo: endDateKey);

    // 1. Try cache first for immediate offline rendering
    try {
      final cacheSnapshot = await rangeQuery.get(const GetOptions(source: Source.cache));
      if (cacheSnapshot.docs.isNotEmpty) {
        return cacheSnapshot.docs
            .map((doc) => AttendanceModel.fromFirestore(doc))
            .toList();
      }
    } catch (_) {}

    // 2. Fetch from server
    try {
      final snapshot = await rangeQuery.get().timeout(const Duration(seconds: 4));
      return snapshot.docs
          .map((doc) => AttendanceModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      if (e is StateError) rethrow;

      // In case composite index is missing or query times out, fallback to class query filtered in memory
      try {
        final fallbackQuery = firestore
            .collection(collectionPath)
            .where('institutionId', isEqualTo: instId)
            .where('classId', isEqualTo: classId);

        final fallbackSnapshot = await fallbackQuery.get().timeout(const Duration(seconds: 4));
        return fallbackSnapshot.docs
            .map((doc) => AttendanceModel.fromFirestore(doc))
            .where((m) => m.dateKey.compareTo(startDateKey) >= 0 && m.dateKey.compareTo(endDateKey) <= 0)
            .toList();
      } catch (_) {
        try {
          final cacheFallback = await firestore
              .collection(collectionPath)
              .where('institutionId', isEqualTo: instId)
              .where('classId', isEqualTo: classId)
              .get(const GetOptions(source: Source.cache));

          return cacheFallback.docs
              .map((doc) => AttendanceModel.fromFirestore(doc))
              .where((m) => m.dateKey.compareTo(startDateKey) >= 0 && m.dateKey.compareTo(endDateKey) <= 0)
              .toList();
        } catch (_) {}
      }

      return [];
    }
  }

  @override
  Future<List<AttendanceModel>> getAttendanceForClassAndDateRangeStrict(
    String classId,
    String startDateKey,
    String endDateKey,
  ) async {
    final instId = _requireInstitutionId();
    // Server only: an offline cache read would succeed with whatever happens
    // to be cached (often nothing) and be indistinguishable from "no records".
    const serverOnly = GetOptions(source: Source.server);
    const timeout = Duration(seconds: 15);
    final classQuery = firestore
        .collection(collectionPath)
        .where('institutionId', isEqualTo: instId)
        .where('classId', isEqualTo: classId);

    QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await classQuery
          .where('dateKey', isGreaterThanOrEqualTo: startDateKey)
          .where('dateKey', isLessThanOrEqualTo: endDateKey)
          .get(serverOnly)
          .timeout(timeout);
    } on FirebaseException catch (e) {
      // Missing composite index only: same rules-compatible class query,
      // filtered in memory. Every other failure propagates.
      if (e.code != 'failed-precondition') rethrow;
      snapshot = await classQuery.get(serverOnly).timeout(timeout);
    }

    return snapshot.docs
        .map((doc) => AttendanceModel.fromFirestore(doc))
        .where((m) =>
            m.dateKey.compareTo(startDateKey) >= 0 &&
            m.dateKey.compareTo(endDateKey) <= 0)
        .toList();
  }
}
