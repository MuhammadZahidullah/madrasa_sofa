import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/teaching_assignment_model.dart';
import '../models/teacher_class_access_model.dart';

abstract class TeachingAssignmentRemoteDataSource {
  Future<List<TeachingAssignmentModel>> getAssignmentsByTeacher(String teacherId);
  Future<void> saveTeacherAssignments(String teacherId, List<TeachingAssignmentModel> assignments);
  Future<void> deleteAssignmentsByTeacher(String teacherId);
}

class TeachingAssignmentRemoteDataSourceImpl implements TeachingAssignmentRemoteDataSource {
  final FirebaseFirestore firestore;
  final String collectionPath = 'teachingAssignments';
  final String accessCollectionPath = 'teacherClassAccess';
  final String? Function()? institutionIdResolver;

  TeachingAssignmentRemoteDataSourceImpl({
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
  Future<List<TeachingAssignmentModel>> getAssignmentsByTeacher(String teacherId) async {
    final instId = _requireInstitutionId();
    final query = firestore
        .collection(collectionPath)
        .where('institutionId', isEqualTo: instId)
        .where('teacherId', isEqualTo: teacherId);

    // 1. Try cache first for immediate offline rendering
    try {
      final cacheSnapshot = await query.get(const GetOptions(source: Source.cache));
      if (cacheSnapshot.docs.isNotEmpty) {
        return cacheSnapshot.docs
            .map((doc) => TeachingAssignmentModel.fromFirestore(doc))
            .toList();
      }
    } catch (_) {
      // Not in cache, proceed to server
    }

    try {
      final snapshot = await query.get().timeout(const Duration(seconds: 3));
      return snapshot.docs
          .map((doc) => TeachingAssignmentModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      if (e is StateError) rethrow;
      // Fallback to cache if server timed out or failed
      try {
        final fallback = await query.get(const GetOptions(source: Source.cache));
        if (fallback.docs.isNotEmpty) {
          return fallback.docs
              .map((doc) => TeachingAssignmentModel.fromFirestore(doc))
              .toList();
        }
      } catch (_) {}

      throw Exception('no-offline-data');
    }
  }

  @override
  Future<void> saveTeacherAssignments(String teacherId, List<TeachingAssignmentModel> assignments) async {
    final instId = _requireInstitutionId();
    try {
      final batch = firestore.batch();
      final collection = firestore.collection(collectionPath);
      final accessCollection = firestore.collection(accessCollectionPath);

      // 1. Delete all existing assignments for this teacher in the active institution
      final existingSnapshot = await collection
          .where('institutionId', isEqualTo: instId)
          .where('teacherId', isEqualTo: teacherId)
          .get();

      for (var doc in existingSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // 1b. Delete all existing access documents for this teacher in the active institution
      final existingAccessSnapshot = await accessCollection
          .where('institutionId', isEqualTo: instId)
          .where('teacherId', isEqualTo: teacherId)
          .get();

      for (var doc in existingAccessSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // 2. Insert the new assignments with validated institutionId
      for (var assignment in assignments) {
        final docRef = collection.doc(); // Generate new ID for each assignment
        final stampedAssignment = TeachingAssignmentModel(
          id: docRef.id,
          teacherId: teacherId,
          classId: assignment.classId,
          subjectId: assignment.subjectId,
          isActive: assignment.isActive,
          createdAt: assignment.createdAt,
          institutionId: instId,
        );
        batch.set(docRef, stampedAssignment.toFirestore());
      }

      // 3. Derive unique active classIds and create access documents with active subjectIds
      final activeAssignments = assignments.where((a) => a.isActive).toList();
      final activeClassIds = activeAssignments
          .map((a) => a.classId)
          .toSet();

      final now = DateTime.now();
      for (var classId in activeClassIds) {
        final accessId = TeacherClassAccessModel.generateId(teacherId, classId);
        final accessDocRef = accessCollection.doc(accessId);

        // Verify that existing document (if any) belongs to this institution
        final existingAccessDoc = await accessDocRef.get();
        if (existingAccessDoc.exists) {
          final existingData = existingAccessDoc.data() as Map<String, dynamic>? ?? {};
          final existingInstId = existingData['institutionId'] as String?;
          if (existingInstId != null && existingInstId.isNotEmpty && existingInstId != instId) {
            throw StateError('Cannot overwrite teacher class access belonging to another institution');
          }
        }
        
        final subjectIdsForClass = activeAssignments
            .where((a) => a.classId == classId)
            .map((a) => a.subjectId)
            .toSet()
            .toList();

        final accessModel = TeacherClassAccessModel(
          teacherId: teacherId,
          classId: classId,
          subjectIds: subjectIdsForClass,
          isActive: true,
          updatedAt: now,
          institutionId: instId,
        );
        
        batch.set(accessDocRef, accessModel.toFirestore());
      }

      await batch.commit();
    } catch (e) {
      if (e is StateError) rethrow;
      throw Exception('Failed to save teaching assignments: $e');
    }
  }

  @override
  Future<void> deleteAssignmentsByTeacher(String teacherId) async {
    final instId = _requireInstitutionId();
    try {
      final batch = firestore.batch();
      final collection = firestore.collection(collectionPath);
      final accessCollection = firestore.collection(accessCollectionPath);
      
      final existingSnapshot = await collection
          .where('institutionId', isEqualTo: instId)
          .where('teacherId', isEqualTo: teacherId)
          .get();

      for (var doc in existingSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Delete access documents as well for this institution
      final existingAccessSnapshot = await accessCollection
          .where('institutionId', isEqualTo: instId)
          .where('teacherId', isEqualTo: teacherId)
          .get();
          
      for (var doc in existingAccessSnapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      if (e is StateError) rethrow;
      throw Exception('Failed to delete teaching assignments: $e');
    }
  }
}
