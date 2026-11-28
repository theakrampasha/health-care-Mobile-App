import '../services/api_client.dart';

class AuthService {
  final ApiClient _client;

  AuthService(this._client);

  Future<Map<String, dynamic>> login({
    required int hospitalId,
    required String phone,
    required String password,
  }) async {
    final res = await _client.dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {
        'hospitalId': hospitalId,
        'phone': phone,
        'password': password,
      },
    );
    final data = res.data ?? {};
    await _client.saveSession(
      token: data['accessToken'] as String,
      hospitalId: (data['hospitalId'] as num).toInt(),
      userId: (data['userId'] as num).toInt(),
    );
    return data;
  }

  Future<Map<String, dynamic>> register({
    required int hospitalId,
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) async {
    final res = await _client.dio.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'hospitalId': hospitalId,
        'fullName': fullName,
        'phone': phone,
        'email': email,
        'password': password,
      },
    );
    final data = res.data ?? {};
    await _client.saveSession(
      token: data['accessToken'] as String,
      hospitalId: (data['hospitalId'] as num).toInt(),
      userId: (data['userId'] as num).toInt(),
      patientId: (data['patientId'] as num?)?.toInt(),
    );
    return data;
  }

  Future<void> logout() => _client.clearSession();
}
