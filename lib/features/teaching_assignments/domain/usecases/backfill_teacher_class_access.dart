import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/teacher_class_access_model.dart';
import '../../data/models/teaching_assignment_model.dart';

class BackfillResult {
  final int totalAccessDocsInspected;
  final int updatedCount;
  final int alreadyUpToDateCount;
  final List<String> updatedAccessIds;
  final List<String> errors;

  const BackfillResult({
    required this.totalAccessDocsInspected,
    required this.updatedCount,
    required this.alreadyUpToDateCount,
    required this.updatedAccessIds,
    required this.errors,
  });

  @override
  String toString() {
    return 'BackfillResult(inspected: $totalAccessDocsInspected, updated: $updatedCount, upToDate: $alreadyUpToDateCount, errors: ${errors.length})';
  }
}

/// Safe, idempotent backfill utility for existing teachers whose
/// `teacherClassAccess` records do not contain `subjectIds`.
///
/// Principles:
/// 1. Reads `teachingAssignments` as the sole academic source of truth.
/// 2. Never modifies `teachingAssignments`.
/// 3. Updates only `teacherClassAccess` authorization index records.
/// 4. Idempotent: Skips documents whose `subjectIds` already match active assignments.
/// 5. Never runs silently or automatically without explicit invocation.
class BackfillTeacherClassAccess {
  final FirebaseFirestore firestore;
  final String? Function()? institutionIdResolver;

  BackfillTeacherClassAccess({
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

  Future<BackfillResult> execute({String? specificTeacherId}) async {
    final instId = _requireInstitutionId();
    final updatedAccessIds = <String>[];
    final errors = <String>[];
    int alreadyUpToDateCount = 0;
    int inspectedCount = 0;

    try {
      // 1. Fetch teaching assignments scoped to active institution
      Query assignmentsQuery = firestore
          .collection('teachingAssignments')
          .where('institutionId', isEqualTo: instId);
      if (specificTeacherId != null && specificTeacherId.isNotEmpty) {
        assignmentsQuery = assignmentsQuery.where('teacherId', isEqualTo: specificTeacherId);
      }

      final assignmentsSnap = await assignmentsQuery.get();
      final allAssignments = assignmentsSnap.docs
          .map((doc) => TeachingAssignmentModel.fromFirestore(doc))
          .toList();

      // Group active assignments by teacherId and then classId
      final teacherClassSubjects = <String, Map<String, Set<String>>>{};

      for (final assignment in allAssignments) {
        if (!assignment.isActive) continue;
        teacherClassSubjects
            .putIfAbsent(assignment.teacherId, () => {})
            .putIfAbsent(assignment.classId, () => {})
            .add(assignment.subjectId);
      }

      final accessCollection = firestore.collection('teacherClassAccess');

      for (final teacherEntry in teacherClassSubjects.entries) {
        final teacherId = teacherEntry.key;
        final classMap = teacherEntry.value;

        for (final classEntry in classMap.entries) {
          final classId = classEntry.key;
          final expectedSubjectIds = classEntry.value.toList()..sort();

          inspectedCount++;
          final accessId = TeacherClassAccessModel.generateId(teacherId, classId);
          final docRef = accessCollection.doc(accessId);

          try {
            final docSnap = await docRef.get();

            if (docSnap.exists) {
              final data = docSnap.data() as Map<String, dynamic>? ?? {};
              final existingInstId = data['institutionId'] as String?;
              if (existingInstId != null && existingInstId.isNotEmpty && existingInstId != instId) {
                errors.add('Access doc $accessId belongs to another institution ($existingInstId)');
                continue;
              }

              final existingSubjectIdsRaw = data['subjectIds'];
              List<String> existingSubjectIds = [];
              if (existingSubjectIdsRaw is List) {
                existingSubjectIds = existingSubjectIdsRaw.map((e) => e.toString()).toList()..sort();
              }

              // Check if already up to date
              final bool matches = existingSubjectIds.length == expectedSubjectIds.length &&
                  List.generate(
                    existingSubjectIds.length,
                    (i) => existingSubjectIds[i] == expectedSubjectIds[i],
                  ).every((b) => b);

              if (matches && data['isActive'] == true) {
                alreadyUpToDateCount++;
                continue;
              }
            }

            // Write updated authorization index with institutionId
            await docRef.set({
              'teacherId': teacherId,
              'classId': classId,
              'subjectIds': expectedSubjectIds,
              'isActive': true,
              'institutionId': instId,
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));

            updatedAccessIds.add(accessId);
          } catch (e) {
            errors.add('Failed to update $accessId: $e');
          }
        }
      }
    } catch (e) {
      errors.add('Backfill query failed: $e');
    }

    return BackfillResult(
      totalAccessDocsInspected: inspectedCount,
      updatedCount: updatedAccessIds.length,
      alreadyUpToDateCount: alreadyUpToDateCount,
      updatedAccessIds: updatedAccessIds,
      errors: errors,
    );
  }
}
