import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import '../config/api_config.dart';
import '../services/auth_service.dart';

enum UserRole { patient, doctor, receptionist, hospitalAdmin, superAdmin }

class AuthProvider extends ChangeNotifier {
  final AuthService? _authService;

  AuthProvider({this._authService});

  bool _isAuthenticated = false;
  bool _hasSeenOnboarding = false;
  bool _isLiveBackend = false;
  bool _isLoading = false;
  String? _errorMessage;
  UserRole _role = UserRole.patient;
  String _userName = 'Aarav Sharma';
  String _phone = '+91 98765 43210';
  String _email = 'aarav.sharma@example.com';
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

  void completeOnboarding() {
    _hasSeenOnboarding = true;
    notifyListeners();
  }

  Future<bool> loginLive({
    required int hospitalId,
    required String phone,
    required String password,
  }) async {
    if (_authService == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _authService.login(
        hospitalId: hospitalId,
        phone: phone.trim(),
        password: password,
      );
      _isAuthenticated = true;
      _isLiveBackend = true;
      _hospitalId = (data['hospitalId'] as num).toInt();
      _userName = data['fullName'] as String? ?? _userName;
      _phone = phone.trim();
      final roles = (data['roles'] as List?)?.map((e) => e.toString()).toList() ?? [];
      _role = roles.contains('ROLE_HOSPITAL_ADMIN')
          ? UserRole.hospitalAdmin
          : UserRole.patient;
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _isLoading = false;
      _errorMessage = e.response?.data is Map
          ? (e.response!.data['message']?.toString() ?? 'Login failed')
          : 'Cannot reach backend at ${ApiConfig.baseUrl}. Start Spring Boot on port 8080 and set Server IP for a physical phone, or use Demo Mode.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> registerLive({
    required int hospitalId,
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) async {
    if (_authService == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _authService.register(
        hospitalId: hospitalId,
        fullName: fullName.trim(),
        phone: phone.trim(),
        email: email?.trim(),
        password: password,
      );
      _isAuthenticated = true;
      _isLiveBackend = true;
      _hospitalId = (data['hospitalId'] as num).toInt();
      _patientId = (data['patientId'] as num?)?.toInt();
      _userName = data['fullName'] as String? ?? fullName;
      _phone = phone.trim();
      if (email != null && email.isNotEmpty) _email = email.trim();
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _isLoading = false;
      _errorMessage = e.response?.data is Map
          ? (e.response!.data['message']?.toString() ?? 'Registration failed')
          : 'Cannot reach backend at ${ApiConfig.baseUrl}. Start Spring Boot on port 8080 and set Server IP for a physical phone, or tap Continue in Demo Mode.';
      notifyListeners();
      return false;
    }
  }

  void loginDemo({
    required String identifier,
    UserRole role = UserRole.patient,
  }) {
    _isAuthenticated = true;
    _isLiveBackend = false;
    _errorMessage = null;
    _role = role;
    if (identifier.contains('@')) {
      _email = identifier;
    } else if (identifier.trim().isNotEmpty) {
      _phone = identifier;
    }
    notifyListeners();
  }

  void registerDemo({
    required String name,
    required String phone,
    required String email,
  }) {
    _userName = name.trim().isEmpty ? 'Aarav Sharma' : name.trim();
    _phone = phone.trim().isEmpty ? '+91 98765 43210' : phone.trim();
    _email = email.trim().isEmpty ? 'aarav.sharma@example.com' : email.trim();
    _isAuthenticated = true;
    _isLiveBackend = false;
    _role = UserRole.patient;
    notifyListeners();
  }

  Future<void> logout() async {
    await _authService?.logout();
    _isAuthenticated = false;
    _isLiveBackend = false;
    _patientId = null;
    notifyListeners();
  }
}
