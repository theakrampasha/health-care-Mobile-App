import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists synthetic Demo Mode customizations locally across app restarts,
/// completely isolated from live Spring Boot / MySQL data.
class DemoPersistenceService {
  static const String _storeKey = 'mc_demo_shared_state_v1';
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
    } catch (_) {
      // Ignore storage errors in headless test environments if unmocked.
    }
  }

  Future<void> clearDemoState() async {
    try {
      await _storage.delete(key: _storeKey);
    } catch (_) {}
  }
}
