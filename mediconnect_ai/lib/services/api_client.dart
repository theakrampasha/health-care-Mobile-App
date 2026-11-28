import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/api_config.dart';

class ApiClient {
  final Dio dio;
  final FlutterSecureStorage storage;

  static const String _tokenKey = 'mc_access_token';
  static const String _hospitalIdKey = 'mc_hospital_id';
  static const String _userIdKey = 'mc_user_id';
  static const String _patientIdKey = 'mc_patient_id';

  ApiClient({FlutterSecureStorage? secureStorage})
      : storage = secureStorage ?? const FlutterSecureStorage(),
        dio = Dio(
          BaseOptions(
            baseUrl: ApiConfig.baseUrl,
            connectTimeout: ApiConfig.connectTimeout,
            receiveTimeout: ApiConfig.receiveTimeout,
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          options.baseUrl = ApiConfig.baseUrl;
          final token = await storage.read(key: _tokenKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  Future<void> saveSession({
    required String token,
    required int hospitalId,
    required int userId,
    int? patientId,
  }) async {
    await storage.write(key: _tokenKey, value: token);
    await storage.write(key: _hospitalIdKey, value: hospitalId.toString());
    await storage.write(key: _userIdKey, value: userId.toString());
    if (patientId != null) {
      await storage.write(key: _patientIdKey, value: patientId.toString());
    }
  }

  Future<int?> getPatientId() async {
    final val = await storage.read(key: _patientIdKey);
    return val != null ? int.tryParse(val) : null;
  }

  Future<void> clearSession() async {
    await storage.delete(key: _tokenKey);
    await storage.delete(key: _hospitalIdKey);
    await storage.delete(key: _userIdKey);
    await storage.delete(key: _patientIdKey);
  }
}
