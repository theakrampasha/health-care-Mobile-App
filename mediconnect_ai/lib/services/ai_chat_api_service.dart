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

  Future<Map<String, dynamic>> testWhatsAppWebhook({
    required String phone,
    required String message,
  }) async {
    _dio.options.baseUrl = ApiConfig.aiBaseUrl;
    final res = await _dio.post<Map<String, dynamic>>(
      '/webhooks/whatsapp',
      data: {
        'entry': [
          {
            'changes': [
              {
                'value': {
                  'messages': [
                    {
                      'id': 'app-wa-${DateTime.now().millisecondsSinceEpoch}',
                      'from': phone,
                      'type': 'text',
                      'text': {'body': message},
                    }
                  ]
                }
              }
            ]
          }
        ]
      },
    );
    return res.data ?? {};
  }

  Future<Map<String, dynamic>> testTelephonyTurn({
    required String callerPhone,
    required int hospitalId,
    required String transcript,
  }) async {
    _dio.options.baseUrl = ApiConfig.aiBaseUrl;
    final res = await _dio.post<Map<String, dynamic>>(
      '/webhooks/telephony',
      data: {
        'call_sid': 'APP-CALL-${DateTime.now().millisecondsSinceEpoch}',
        'hospital_id': hospitalId,
        'caller_phone': callerPhone,
        'transcript': transcript,
        'language': 'English',
        'is_call_start': true,
        'recording_consent': false,
      },
    );
    return res.data ?? {};
  }
}
