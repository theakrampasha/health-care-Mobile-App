class ApiConfig {
  ApiConfig._();

  /// Override with: flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080/api/v1
  /// Defaults to 10.0.2.2:8080 for Android Emulator -> localhost Spring Boot.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080/api/v1',
  );

  static const Duration connectTimeout = Duration(seconds: 6);
  static const Duration receiveTimeout = Duration(seconds: 10);
}
