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

  TeachingAssignmentRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<TeachingAssignmentModel>> getAssignmentsByTeacher(String teacherId) async {
    try {
      final snapshot = await firestore
          .collection('teachingAssignments')
          .where('teacherId', isEqualTo: teacherId)
          .get();

      debugPrint('=== DEBUG LOG: TEACHING ASSIGNMENTS ===');
      debugPrint('TEACHING ASSIGNMENTS: number returned by GetAssignmentsByTeacher: ${snapshot.docs.length}');
      return snapshot.docs
          .map((doc) {
            final a = TeachingAssignmentModel.fromFirestore(doc);
            debugPrint('ASSIGNMENT: id=${doc.id}, teacherId=${a.teacherId}, classId=${a.classId}, subjectId=${a.subjectId}, isActive=${a.isActive}');
            return a;
          })
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch assignments for teacher: $e');
    }
  }

  @override
  Future<void> saveTeacherAssignments(String teacherId, List<TeachingAssignmentModel> assignments) async {
    try {
      final batch = firestore.batch();
      final collection = firestore.collection(collectionPath);
      final accessCollection = firestore.collection(accessCollectionPath);

      // 1. Delete all existing assignments for this teacher
      final existingSnapshot = await collection
          .where('teacherId', isEqualTo: teacherId)
          .get();

      for (var doc in existingSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // 1b. Delete all existing access documents for this teacher
      final existingAccessSnapshot = await accessCollection
          .where('teacherId', isEqualTo: teacherId)
          .get();

      for (var doc in existingAccessSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // 2. Insert the new assignments
      for (var assignment in assignments) {
        final docRef = collection.doc(); // Generate new ID for each assignment
        batch.set(docRef, assignment.toFirestore());
      }

      // 3. Derive unique active classIds and create access documents
      final activeClassIds = assignments
          .where((a) => a.isActive)
          .map((a) => a.classId)
          .toSet();

      final now = DateTime.now();
      for (var classId in activeClassIds) {
        final accessId = TeacherClassAccessModel.generateId(teacherId, classId);
        final accessDocRef = accessCollection.doc(accessId);
        
        final accessModel = TeacherClassAccessModel(
          teacherId: teacherId,
          classId: classId,
          isActive: true,
          updatedAt: now,
        );
        
        batch.set(accessDocRef, accessModel.toFirestore());
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to save teaching assignments: $e');
    }
  }

  @override
  Future<void> deleteAssignmentsByTeacher(String teacherId) async {
    try {
      final batch = firestore.batch();
      final collection = firestore.collection(collectionPath);
      final accessCollection = firestore.collection(accessCollectionPath);
      
      final existingSnapshot = await collection
          .where('teacherId', isEqualTo: teacherId)
          .get();

      for (var doc in existingSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Delete access documents as well
      final existingAccessSnapshot = await accessCollection
          .where('teacherId', isEqualTo: teacherId)
          .get();
          
      for (var doc in existingAccessSnapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to delete teaching assignments: $e');
    }
  }
}
