import 'package:material_ui/material_ui.dart';

enum UserRole { patient, doctor, receptionist, hospitalAdmin, superAdmin }

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  bool _hasSeenOnboarding = false;
  UserRole _role = UserRole.patient;
  String _userName = 'Aarav Sharma';
  String _phone = '+91 98765 43210';
  String _email = 'aarav.sharma@example.com';

  bool get isAuthenticated => _isAuthenticated;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  UserRole get role => _role;
  String get userName => _userName;
  String get phone => _phone;
  String get email => _email;

  void completeOnboarding() {
    _hasSeenOnboarding = true;
    notifyListeners();
  }

  void loginDemo({
    required String identifier,
    UserRole role = UserRole.patient,
  }) {
    _isAuthenticated = true;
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
    _role = UserRole.patient;
    notifyListeners();
  }

  void logout() {
    _isAuthenticated = false;
    notifyListeners();
  }
}
