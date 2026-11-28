class ApiConfig {
  ApiConfig._();

  /// Override with: flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080/api/v1
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080/api/v1',
  );

  /// Override with: flutter run --dart-define=AI_BASE_URL=http://192.168.1.10:8000/api/v1
  static const String aiBaseUrl = String.fromEnvironment(
    'AI_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  static const Duration connectTimeout = Duration(seconds: 6);
  static const Duration receiveTimeout = Duration(seconds: 12);
}
