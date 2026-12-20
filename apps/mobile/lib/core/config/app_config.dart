import 'package:flutter/foundation.dart';

enum AppEnvironment { development, production }

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.useMockApi,
    required this.apiBaseUrl,
  });

  final AppEnvironment environment;
  final bool useMockApi;
  final String apiBaseUrl;

  static const _envName = String.fromEnvironment('APP_ENV', defaultValue: 'development');
  static const _useMock = bool.fromEnvironment('USE_MOCK_API', defaultValue: true);
  static const _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080/api/v1',
  );

  factory AppConfig.fromEnvironment() {
    final env = _envName.toLowerCase() == 'production'
        ? AppEnvironment.production
        : AppEnvironment.development;
    final useMock = _useMock && env == AppEnvironment.development;
    return AppConfig(environment: env, useMockApi: useMock, apiBaseUrl: _baseUrl);
  }

  bool get isDevelopment => environment == AppEnvironment.development;
  bool get showDemoBanner => isDevelopment && useMockApi && !kReleaseMode;
}
