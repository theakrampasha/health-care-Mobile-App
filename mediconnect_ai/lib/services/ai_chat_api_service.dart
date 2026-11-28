import 'package:dio/dio.dart';
import '../config/api_config.dart';

class AiChatApiService {
  final Dio _dio;

  AiChatApiService()
      : _dio = Dio(
          BaseOptions(
            baseUrl: ApiConfig.aiBaseUrl,
            connectTimeout: ApiConfig.connectTimeout,
            receiveTimeout: ApiConfig.receiveTimeout,
            headers: {'Content-Type': 'application/json'},
          ),
        );

  Future<Map<String, dynamic>> sendMessage({
    required String sessionId,
    required int hospitalId,
    required String message,
    required String language,
    int? patientId,
  }) async {
    _dio.options.baseUrl = ApiConfig.aiBaseUrl;
    final res = await _dio.post<Map<String, dynamic>>(
      '/ai/chat',
      data: {
        'session_id': sessionId,
        'hospital_id': hospitalId,
        'patient_id': patientId,
        'channel': 'APP_CHAT',
        'language': language,
        'message': message,
      },
    );
    return res.data ?? {};
  }
}
