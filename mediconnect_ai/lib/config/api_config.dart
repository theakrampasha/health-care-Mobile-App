class ApiConfig {
  ApiConfig._();

  static const String _defaultBackendUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080/api/v1',
  );

  static const String _defaultAiUrl = String.fromEnvironment(
    'AI_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  static String _runtimeHostOverride = '';

  static String get baseUrl => _runtimeHostOverride.isNotEmpty
      ? 'http://$_runtimeHostOverride:8080/api/v1'
      : _defaultBackendUrl;

  static String get aiBaseUrl => _runtimeHostOverride.isNotEmpty
      ? 'http://$_runtimeHostOverride:8000/api/v1'
      : _defaultAiUrl;

  static String get currentHost {
    if (_runtimeHostOverride.isNotEmpty) return _runtimeHostOverride;
    return Uri.tryParse(_defaultBackendUrl)?.host ?? '10.0.2.2';
  }

  static void setServerHost(String host) {
    _runtimeHostOverride = host.trim();
  }

  static const Duration connectTimeout = Duration(seconds: 6);
  static const Duration receiveTimeout = Duration(seconds: 12);
}
