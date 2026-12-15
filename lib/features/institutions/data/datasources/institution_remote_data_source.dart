import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import '../models/institution_model.dart';
import '../models/institution_request_model.dart';

abstract class InstitutionRemoteDataSource {
  Future<List<InstitutionModel>> getInstitutions();

  /// Reads a single institution document. Tenant users may read only their
  /// own institution (enforced by Firestore rules). Returns null if missing.
  Future<InstitutionModel?> getInstitutionById(String institutionId);
  Future<void> addInstitution({
    required String name,
    String? code,
    required String contactEmail,
    String? phone,
  });
  Future<void> createInstitutionAdmin({
    required String institutionId,
    required String name,
    required String email,
    required String password,
  });
  Future<void> updateInstitutionStatus({
    required String institutionId,
    required bool isActive,
  });
  Future<void> updateInstitutionApprovalStatus({
    required String institutionId,
    required String status,
  });
  Future<void> submitInstitutionRequest(InstitutionRequestModel request);
  Future<List<InstitutionRequestModel>> getInstitutionRequests();
  Future<void> approveInstitutionRequest(InstitutionRequestModel request);
  Future<void> rejectInstitutionRequest(String requestId, {String? reason});
}

class InstitutionRemoteDataSourceImpl implements InstitutionRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseFunctions functions;

  InstitutionRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
    String region = 'us-central1',
  })  : firestore = firestore ?? FirebaseFirestore.instance,
        functions = functions ??
            FirebaseFunctions.instanceFor(region: region);

  @override
  Future<List<InstitutionModel>> getInstitutions() async {
    final snapshot = await firestore.collection('institutions').get();
    final institutions = snapshot.docs
        .map((doc) => InstitutionModel.fromFirestore(doc))
        .toList();
    institutions.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return institutions;
  }

  @override
  Future<InstitutionModel?> getInstitutionById(String institutionId) async {
    final doc =
        await firestore.collection('institutions').doc(institutionId).get();
    if (!doc.exists) return null;
    return InstitutionModel.fromFirestore(doc);
  }

  @override
  Future<void> addInstitution({
    required String name,
    String? code,
    required String contactEmail,
    String? phone,
  }) async {
    final docRef = firestore.collection('institutions').doc();
    final trimmedName = name.trim();
    final trimmedCode = code?.trim() ?? '';
    final trimmedEmail = contactEmail.trim();
    final trimmedPhone = phone?.trim() ?? '';

    final data = <String, dynamic>{
      'name': trimmedName,
      if (trimmedCode.isNotEmpty) 'code': trimmedCode,
      'contactEmail': trimmedEmail,
      if (trimmedPhone.isNotEmpty) 'phone': trimmedPhone,
      'isActive': true,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    };

    await docRef.set(data);
  }

  @override
  Future<void> createInstitutionAdmin({
    required String institutionId,
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final callable = functions.httpsCallable('createInstitutionAdmin');
      final result = await callable.call<dynamic>({
        'institutionId': institutionId.trim(),
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
      });

      final data = result.data;
      if (data is Map && data['success'] != true) {
        throw Exception(
          data['message'] as String? ?? 'Failed to create institution admin',
        );
      }
    } on FirebaseFunctionsException catch (e) {
      throw Exception(e.message ?? e.code);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception(e.toString());
    }
  }

  @override
  Future<void> updateInstitutionStatus({
    required String institutionId,
    required bool isActive,
  }) async {
    await firestore.collection('institutions').doc(institutionId).update({
      'isActive': isActive,
    });
  }

  @override
  Future<void> updateInstitutionApprovalStatus({
    required String institutionId,
    required String status,
  }) async {
    await firestore.collection('institutions').doc(institutionId).update({
      'status': status,
    });
  }

  @override
  Future<void> submitInstitutionRequest(InstitutionRequestModel request) async {
    final docRef = firestore.collection('institutionRequests').doc();
    await docRef.set(request.toFirestoreCreate());
  }

  @override
  Future<List<InstitutionRequestModel>> getInstitutionRequests() async {
    final snapshot = await firestore
        .collection('institutionRequests')
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => InstitutionRequestModel.fromFirestore(doc))
        .toList();
  }

  @override
  Future<void> approveInstitutionRequest(InstitutionRequestModel request) async {
    final requestRef =
        firestore.collection('institutionRequests').doc(request.id);
    final requestSnap = await requestRef.get();
    if (!requestSnap.exists) {
      throw Exception('Request not found');
    }
    final requestData = requestSnap.data() as Map<String, dynamic>? ?? {};
    if (requestData['status'] == 'approved' ||
        requestData['approvedInstitutionId'] != null) {
      return; // Already approved, prevent duplicate institution creation
    }

    final newInstRef = firestore.collection('institutions').doc();
    final batch = firestore.batch();

    String candidateCode =
        request.name.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase();
    if (candidateCode.length > 8) {
      candidateCode = candidateCode.substring(0, 8);
    }

    final institutionData = <String, dynamic>{
      'name': request.name.trim(),
      if (candidateCode.isNotEmpty) 'code': candidateCode,
      'contactEmail': request.email.trim().toLowerCase(),
      if (request.phone.trim().isNotEmpty) 'phone': request.phone.trim(),
      if (request.address.trim().isNotEmpty) 'address': request.address.trim(),
      'institutionType': request.institutionType.trim().toLowerCase(),
      'isActive': true,
      'status': 'approved',
      'createdAt': FieldValue.serverTimestamp(),
    };

    batch.set(newInstRef, institutionData);
    batch.update(requestRef, {
      'status': 'approved',
      'approvedInstitutionId': newInstRef.id,
      'reviewedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  @override
  Future<void> rejectInstitutionRequest(String requestId, {String? reason}) async {
    await firestore.collection('institutionRequests').doc(requestId).update({
      'status': 'rejected',
      if (reason != null && reason.trim().isNotEmpty)
        'rejectionReason': reason.trim(),
      'reviewedAt': FieldValue.serverTimestamp(),
    });
  }
}
