import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_model.dart';

abstract class StudentRemoteDataSource {
  Future<List<StudentModel>> getStudents();
  Future<List<StudentModel>> getStudentsByClassId(String classId);
  Future<StudentModel> getStudentById(String id);
  Future<void> addStudent(StudentModel student);
  Future<void> updateStudent(StudentModel student);
  Future<void> deleteStudent(String id);
}

class StudentRemoteDataSourceImpl implements StudentRemoteDataSource {
  final FirebaseFirestore firestore;

  StudentRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<StudentModel>> getStudents() async {
    final snapshot = await firestore.collection('students').get();
    return snapshot.docs.map((doc) => StudentModel.fromFirestore(doc)).toList();
  }

  @override
  Future<List<StudentModel>> getStudentsByClassId(String classId) async {
    debugPrint('=== DIAGNOSTIC START: Class 1 Student Read Permissions ===');
    debugPrint('DIAGNOSTIC: classId = $classId');

    // [Test 1] Single-document get (Direct document read for existing Class 1 test student)
    const String testStudentDocId = 'uTm6W6fAJDeUx6nifBPF';
    try {
      debugPrint('DIAGNOSTIC [1/2] SINGLE-DOC GET: Reading /students/$testStudentDocId...');
      final docSnap = await firestore.collection('students').doc(testStudentDocId).get();
      debugPrint('DIAGNOSTIC [1/2] SINGLE-DOC GET RESULT: SUCCESS (exists: ${docSnap.exists}, id: ${docSnap.id})');
      if (docSnap.exists && docSnap.data() != null) {
        final data = docSnap.data()!;
        debugPrint('DIAGNOSTIC [1/2] SINGLE-DOC GET DATA: classId=${data['classId']}, isActive=${data['isActive']}, name=${data['name']}');
      }
    } catch (e) {
      debugPrint('DIAGNOSTIC [1/2] SINGLE-DOC GET RESULT: PERMISSION_DENIED / ERROR: $e');
    }

    // [Test 2] Collection query (classId == class_1)
    try {
      debugPrint('DIAGNOSTIC [2/2] COLLECTION QUERY: Querying /students where classId == $classId...');
      final snapshot = await firestore
          .collection('students')
          .where('classId', isEqualTo: classId)
          .get();
      debugPrint('DIAGNOSTIC [2/2] COLLECTION QUERY RESULT: SUCCESS (docs count: ${snapshot.docs.length})');
      debugPrint('=== DIAGNOSTIC END: Class 1 Student Read Permissions ===');
      return snapshot.docs.map((doc) => StudentModel.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('DIAGNOSTIC [2/2] COLLECTION QUERY RESULT: PERMISSION_DENIED / ERROR: $e');
      debugPrint('=== DIAGNOSTIC END: Class 1 Student Read Permissions ===');
      rethrow;
    }
  }

  @override
  Future<StudentModel> getStudentById(String id) async {
    final doc = await firestore.collection('students').doc(id).get();
    if (!doc.exists) {
      throw Exception('Student not found');
    }
    return StudentModel.fromFirestore(doc);
  }

  @override
  Future<void> addStudent(StudentModel student) async {
    final docRef = student.id.isEmpty
        ? firestore.collection('students').doc()
        : firestore.collection('students').doc(student.id);
    await docRef.set(student.toFirestore());
  }

  @override
  Future<void> updateStudent(StudentModel student) async {
    await firestore
        .collection('students')
        .doc(student.id)
        .update(student.toFirestore());
  }

  @override
  Future<void> deleteStudent(String id) async {
    await firestore.collection('students').doc(id).delete();
  }
}
