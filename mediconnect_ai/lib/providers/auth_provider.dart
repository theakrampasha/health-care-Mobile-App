import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../services/auth_service.dart';
import '../services/demo_persistence_service.dart';

enum UserRole { patient, doctor, receptionist, hospitalAdmin, superAdmin }

enum AuthOutcome {
  successPatient,
  successAdmin,
  successStaff,
  notFound,
  invalidCredentials,
  error,
}

class AuthProvider extends ChangeNotifier {
  final AuthService? _authService;
  final DemoPersistenceService _demoStore;

  static const String _reservedAdminPhone = '9998887776';
  static const String _devSalt = 'mc_dev_salt_2026:';
  // SHA-256 of dev-only credential; active only when kDebugMode is true.
  static const String _devAdminPasswordHash =
      'b3c67024b7d167a0a4f72d685406f86dbfcd85f6757a8d1b39e2d7795226f6b3';

  AuthProvider({
    this._authService,
    DemoPersistenceService? demoStore,
  }) : _demoStore = demoStore ?? DemoPersistenceService();

  bool _isAuthenticated = false;
  bool _hasSeenOnboarding = false;
  bool _isLiveBackend = false;
  bool _isLoading = false;
  String? _errorMessage;
  UserRole _role = UserRole.patient;
  String _userName = 'Patient';
  String _phone = '';
  String _email = '';
  int _hospitalId = 1;
  int? _patientId;

  bool get isAuthenticated => _isAuthenticated;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get isLiveBackend => _isLiveBackend;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserRole get role => _role;
  String get userName => _userName;
  String get phone => _phone;
  String get email => _email;
  int get hospitalId => _hospitalId;
  int? get patientId => _patientId;

  String _normalizePhone(String input) {
    final trimmed = input.trim().replaceAll(' ', '');
    if (trimmed.startsWith('+91') && trimmed.length > 10) {
      return trimmed.substring(3);
    }
    return trimmed;
  }

  String _hashPassword(String password) {
    return sha256.convert(utf8.encode('$_devSalt$password')).toString();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void completeOnboarding() {
    _hasSeenOnboarding = true;
    notifyListeners();
  }

  Future<AuthOutcome> signIn({
    required int hospitalId,
    required String phone,
    required String password,
  }) async {
    final normalized = _normalizePhone(phone);
    if (normalized.isEmpty || password.isEmpty) {
      _errorMessage = 'Please enter mobile number and password.';
      notifyListeners();
      return AuthOutcome.invalidCredentials;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // 1. Development-only Hospital Admin authentication (excluded from release builds).
    if (kDebugMode && normalized == _reservedAdminPhone) {
      _isLoading = false;
      if (_hashPassword(password) == _devAdminPasswordHash) {
        _isAuthenticated = true;
        _isLiveBackend = false;
        _role = UserRole.hospitalAdmin;
        _hospitalId = hospitalId;
        _userName = 'Hospital Administrator';
        _phone = normalized;
        _email = 'admin@mediconnect.local';
        notifyListeners();
        return AuthOutcome.successAdmin;
      } else {
        _errorMessage = 'Incorrect mobile number or password.';
        notifyListeners();
        return AuthOutcome.invalidCredentials;
      }
    }

    // 2. Attempt Live Spring Boot Backend authentication when available.
    if (_authService != null) {
      try {
        final data = await _authService.login(
          hospitalId: hospitalId,
          phone: normalized,
          password: password,
        );
        _isAuthenticated = true;
        _isLiveBackend = true;
        _hospitalId = (data['hospitalId'] as num).toInt();
        _userName = data['fullName'] as String? ?? 'User';
        _phone = normalized;
        final roles =
            (data['roles'] as List?)?.map((e) => e.toString()).toList() ?? [];
        if (roles.contains('ROLE_HOSPITAL_ADMIN')) {
          _role = UserRole.hospitalAdmin;
          _isLoading = false;
          notifyListeners();
          return AuthOutcome.successAdmin;
        } else if (roles.contains('ROLE_DOCTOR')) {
          _role = UserRole.doctor;
          _isLoading = false;
          notifyListeners();
          return AuthOutcome.successStaff;
        } else if (roles.contains('ROLE_RECEPTIONIST')) {
          _role = UserRole.receptionist;
          _isLoading = false;
          notifyListeners();
          return AuthOutcome.successStaff;
        }
        _role = UserRole.patient;
        _isLoading = false;
        notifyListeners();
        return AuthOutcome.successPatient;
      } on DioException catch (e) {
        final isNetworkDown =
            e.type == DioExceptionType.connectionTimeout ||
                e.type == DioExceptionType.connectionError ||
                e.response == null;

        if (!isNetworkDown && !kDebugMode) {
          _isLoading = false;
          _errorMessage = 'Incorrect mobile number or password.';
          notifyListeners();
          return AuthOutcome.invalidCredentials;
        }
        // In debug/dev mode, fall through to check local dev registered accounts.
      }
    }

    // 3. Development-only local patient store (excluded from release builds).
    if (kDebugMode) {
      final accounts = await _demoStore.loadDevAccounts();
      final acct = accounts[normalized];
      _isLoading = false;
      if (acct == null) {
        _errorMessage = 'Account not found. Please create an account.';
        notifyListeners();
        return AuthOutcome.notFound;
      }
      if (acct['passwordHash'] != _hashPassword(password)) {
        _errorMessage = 'Incorrect mobile number or password.';
        notifyListeners();
        return AuthOutcome.invalidCredentials;
      }
      _isAuthenticated = true;
      _isLiveBackend = false;
      _role = UserRole.patient;
      _hospitalId = hospitalId;
      _userName = acct['fullName'] as String? ?? 'Patient';
      _phone = normalized;
      _email = acct['email'] as String? ?? '';
      notifyListeners();
      return AuthOutcome.successPatient;
    }

    _isLoading = false;
    _errorMessage =
        'Cannot reach server at ${ApiConfig.baseUrl}. Please try again.';
    notifyListeners();
    return AuthOutcome.error;
  }

  Future<bool> registerAccount({
    required int hospitalId,
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) async {
    final normalized = _normalizePhone(phone);
    if (fullName.trim().isEmpty || normalized.isEmpty || password.isEmpty) {
      _errorMessage = 'Please complete all required fields.';
      notifyListeners();
      return false;
    }
    if (normalized == _reservedAdminPhone) {
      _errorMessage = 'This mobile number is reserved and cannot be registered.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    if (kDebugMode) {
      final accounts = await _demoStore.loadDevAccounts();
      if (accounts.containsKey(normalized)) {
        _isLoading = false;
        _errorMessage = 'An account with this mobile number already exists.';
        notifyListeners();
        return false;
      }
    }

    if (_authService != null) {
      try {
        final data = await _authService.register(
          hospitalId: hospitalId,
          fullName: fullName.trim(),
          phone: normalized,
          email: email?.trim(),
          password: password,
        );
        _isAuthenticated = true;
        _isLiveBackend = true;
        _role = UserRole.patient;
        _hospitalId = (data['hospitalId'] as num).toInt();
        _patientId = (data['patientId'] as num?)?.toInt();
        _userName = data['fullName'] as String? ?? fullName.trim();
        _phone = normalized;
        if (email != null && email.trim().isNotEmpty) _email = email.trim();
        _isLoading = false;
        notifyListeners();
        return true;
      } on DioException catch (e) {
        final isNetworkDown =
            e.type == DioExceptionType.connectionTimeout ||
                e.type == DioExceptionType.connectionError ||
                e.response == null;
        if (!isNetworkDown) {
          _isLoading = false;
          _errorMessage = e.response?.data is Map
              ? (e.response!.data['message']?.toString() ??
                  'Registration failed.')
              : 'An account with this mobile number already exists.';
          notifyListeners();
          return false;
        }
      }
    }

    if (kDebugMode) {
      final accounts = await _demoStore.loadDevAccounts();
      accounts[normalized] = {
        'fullName': fullName.trim(),
        'phone': normalized,
        'email': email?.trim() ?? '',
        'passwordHash': _hashPassword(password),
        'role': 'patient',
      };
      await _demoStore.saveDevAccounts(accounts);

      _isAuthenticated = true;
      _isLiveBackend = false;
      _role = UserRole.patient;
      _hospitalId = hospitalId;
      _userName = fullName.trim();
      _phone = normalized;
      _email = email?.trim() ?? '';
      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    _errorMessage = 'Cannot reach server at ${ApiConfig.baseUrl}.';
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    await _authService?.logout();
    _isAuthenticated = false;
    _isLiveBackend = false;
    _role = UserRole.patient;
    _patientId = null;
    _errorMessage = null;
    notifyListeners();
  }
}
