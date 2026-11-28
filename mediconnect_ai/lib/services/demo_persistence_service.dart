import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists synthetic Demo Mode customizations and dev-only accounts locally
/// across app restarts, completely isolated from live Spring Boot / MySQL data.
class DemoPersistenceService {
  static const String _storeKey = 'mc_demo_shared_state_v1';
  static const String _devAccountsKey = 'mc_dev_accounts_v1';
  final FlutterSecureStorage _storage;

  DemoPersistenceService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<Map<String, dynamic>?> loadDemoState() async {
    try {
      final raw = await _storage.read(key: _storeKey);
      if (raw == null || raw.isEmpty) return null;
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDemoState(Map<String, dynamic> state) async {
    try {
      await _storage.write(key: _storeKey, value: jsonEncode(state));
    } catch (_) {}
  }

  Future<void> clearDemoState() async {
    try {
      await _storage.delete(key: _storeKey);
    } catch (_) {}
  }

  Future<Map<String, Map<String, dynamic>>> loadDevAccounts() async {
    try {
      final raw = await _storage.read(key: _devAccountsKey);
      if (raw == null || raw.isEmpty) return {};
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (k, v) => MapEntry(k, Map<String, dynamic>.from(v as Map)),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> saveDevAccounts(Map<String, Map<String, dynamic>> accounts) async {
    try {
      await _storage.write(key: _devAccountsKey, value: jsonEncode(accounts));
    } catch (_) {}
  }
}
