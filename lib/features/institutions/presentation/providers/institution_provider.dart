import 'package:flutter/material.dart';
import '../../data/datasources/institution_remote_data_source.dart';
import '../../data/repositories/institution_repository_impl.dart';
import '../../domain/entities/institution.dart';
import '../../domain/entities/institution_request.dart';
import '../../domain/usecases/get_institutions.dart';
import '../../domain/usecases/add_institution.dart';
import '../../domain/usecases/create_institution_admin.dart';
import '../../domain/usecases/update_institution_status.dart';
import '../../domain/usecases/update_institution_approval_status.dart';
import '../../domain/usecases/submit_institution_request.dart';
import '../../domain/usecases/get_institution_requests.dart';
import '../../domain/usecases/approve_institution_request.dart';
import '../../domain/usecases/reject_institution_request.dart';

class InstitutionProvider extends ChangeNotifier {
  final GetInstitutions _getInstitutions;
  final AddInstitution? _addInstitution;
  final CreateInstitutionAdmin? _createInstitutionAdmin;
  final UpdateInstitutionStatus? _updateInstitutionStatus;
  final UpdateInstitutionApprovalStatus? _updateInstitutionApprovalStatus;
  final SubmitInstitutionRequest? _submitInstitutionRequest;
  final GetInstitutionRequests? _getInstitutionRequests;
  final ApproveInstitutionRequest? _approveInstitutionRequest;
  final RejectInstitutionRequest? _rejectInstitutionRequest;

  InstitutionProvider({
    GetInstitutions? getInstitutions,
    AddInstitution? addInstitution,
    CreateInstitutionAdmin? createInstitutionAdmin,
    UpdateInstitutionStatus? updateInstitutionStatus,
    UpdateInstitutionApprovalStatus? updateInstitutionApprovalStatus,
    SubmitInstitutionRequest? submitInstitutionRequest,
    GetInstitutionRequests? getInstitutionRequests,
    ApproveInstitutionRequest? approveInstitutionRequest,
    RejectInstitutionRequest? rejectInstitutionRequest,
  })  : _getInstitutions = getInstitutions ??
            GetInstitutions(
              InstitutionRepositoryImpl(
                remoteDataSource: InstitutionRemoteDataSourceImpl(),
              ),
            ),
        _addInstitution = addInstitution,
        _createInstitutionAdmin = createInstitutionAdmin,
        _updateInstitutionStatus = updateInstitutionStatus,
        _updateInstitutionApprovalStatus = updateInstitutionApprovalStatus,
        _submitInstitutionRequest = submitInstitutionRequest,
        _getInstitutionRequests = getInstitutionRequests,
        _approveInstitutionRequest = approveInstitutionRequest,
        _rejectInstitutionRequest = rejectInstitutionRequest;

  List<Institution> _institutions = [];
  List<Institution> get institutions => _institutions;

  List<Institution> _filteredInstitutions = [];
  List<Institution> get filteredInstitutions => _filteredInstitutions;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  Future<void> fetchInstitutions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _institutions = List<Institution>.from(await _getInstitutions.execute());
      _applySearch();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addInstitution({
    required String name,
    String? code,
    required String contactEmail,
    String? phone,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final useCase = _addInstitution ??
          AddInstitution(
            InstitutionRepositoryImpl(
              remoteDataSource: InstitutionRemoteDataSourceImpl(),
            ),
          );
      await useCase.execute(
        name: name,
        code: code,
        contactEmail: contactEmail,
        phone: phone,
      );
      await fetchInstitutions();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> createInstitutionAdmin({
    required String institutionId,
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final useCase = _createInstitutionAdmin ??
          CreateInstitutionAdmin(
            InstitutionRepositoryImpl(
              remoteDataSource: InstitutionRemoteDataSourceImpl(),
            ),
          );
      await useCase.execute(
        institutionId: institutionId,
        name: name,
        email: email,
        password: password,
      );
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleInstitutionStatus({
    required String institutionId,
    required bool isActive,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final useCase = _updateInstitutionStatus ??
          UpdateInstitutionStatus(
            InstitutionRepositoryImpl(
              remoteDataSource: InstitutionRemoteDataSourceImpl(),
            ),
          );
      await useCase.execute(
        institutionId: institutionId,
        isActive: isActive,
      );
      await fetchInstitutions();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateInstitutionApprovalStatus({
    required String institutionId,
    required String status,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final useCase = _updateInstitutionApprovalStatus ??
          UpdateInstitutionApprovalStatus(
            InstitutionRepositoryImpl(
              remoteDataSource: InstitutionRemoteDataSourceImpl(),
            ),
          );
      await useCase.execute(
        institutionId: institutionId,
        status: status,
      );
      await fetchInstitutions();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applySearch();
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _applySearch();
    notifyListeners();
  }

  void _applySearch() {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      _filteredInstitutions = List<Institution>.from(_institutions);
    } else {
      _filteredInstitutions = _institutions.where((institution) {
        final matchesName = institution.name.toLowerCase().contains(query);
        final matchesCode = institution.code.toLowerCase().contains(query);
        final matchesEmail =
            institution.contactEmail?.toLowerCase().contains(query) ?? false;
        final matchesPhone =
            institution.phone?.toLowerCase().contains(query) ?? false;
        return matchesName || matchesCode || matchesEmail || matchesPhone;
      }).toList();
    }
  }

  // ==========================================
  // INSTITUTION REQUESTS STATE & ACTIONS
  // ==========================================

  SubmitInstitutionRequest get _submitRequestUseCase =>
      _submitInstitutionRequest ??
      SubmitInstitutionRequest(
        InstitutionRepositoryImpl(
          remoteDataSource: InstitutionRemoteDataSourceImpl(),
        ),
      );

  GetInstitutionRequests get _getRequestsUseCase =>
      _getInstitutionRequests ??
      GetInstitutionRequests(
        InstitutionRepositoryImpl(
          remoteDataSource: InstitutionRemoteDataSourceImpl(),
        ),
      );

  ApproveInstitutionRequest get _approveRequestUseCase =>
      _approveInstitutionRequest ??
      ApproveInstitutionRequest(
        InstitutionRepositoryImpl(
          remoteDataSource: InstitutionRemoteDataSourceImpl(),
        ),
      );

  RejectInstitutionRequest get _rejectRequestUseCase =>
      _rejectInstitutionRequest ??
      RejectInstitutionRequest(
        InstitutionRepositoryImpl(
          remoteDataSource: InstitutionRemoteDataSourceImpl(),
        ),
      );

  List<InstitutionRequest> _requests = [];
  List<InstitutionRequest> get requests => _requests;

  bool _isLoadingRequests = false;
  bool get isLoadingRequests => _isLoadingRequests;

  bool _isSubmittingRequest = false;
  bool get isSubmittingRequest => _isSubmittingRequest;

  String? _requestError;
  String? get requestError => _requestError;

  Future<bool> submitRequest(InstitutionRequest request) async {
    _isSubmittingRequest = true;
    _requestError = null;
    notifyListeners();

    try {
      await _submitRequestUseCase.execute(request);
      return true;
    } catch (e) {
      _requestError = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isSubmittingRequest = false;
      notifyListeners();
    }
  }

  Future<void> fetchRequests() async {
    _isLoadingRequests = true;
    _requestError = null;
    notifyListeners();

    try {
      _requests = await _getRequestsUseCase.execute();
    } catch (e) {
      _requestError = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingRequests = false;
      notifyListeners();
    }
  }

  Future<bool> approveRequest(InstitutionRequest request) async {
    _isLoadingRequests = true;
    _requestError = null;
    notifyListeners();

    try {
      await _approveRequestUseCase.execute(request);
      await fetchRequests();
      await fetchInstitutions();
      return true;
    } catch (e) {
      _requestError = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoadingRequests = false;
      notifyListeners();
    }
  }

  Future<bool> rejectRequest(String requestId, {String? reason}) async {
    _isLoadingRequests = true;
    _requestError = null;
    notifyListeners();

    try {
      await _rejectRequestUseCase.execute(requestId, reason: reason);
      await fetchRequests();
      return true;
    } catch (e) {
      _requestError = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoadingRequests = false;
      notifyListeners();
    }
  }
}
