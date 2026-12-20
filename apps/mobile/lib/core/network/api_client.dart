import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../errors/app_exception.dart';
import '../security/secure_storage.dart';

class ApiClient {
  ApiClient(this.config, this._secureStorage)
      : dio = Dio(BaseOptions(
          baseUrl: config.apiBaseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 15),
          headers: const {'Content-Type': 'application/json', 'Accept': 'application/json'},
        )) {
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) async {
      final token = await _secureStorage.readAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      handler.next(options);
    }));
    if (kDebugMode) {
      dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: false,
        requestHeader: false,
        responseHeader: false,
        logPrint: (obj) {
          final text = obj.toString();
          // Redact obvious sensitive fields.
          final redacted = text
              .replaceAll(RegExp(r'"password"\s*:\s*"[^"]*"'), '"password":"[REDACTED]"')
              .replaceAll(RegExp(r'"token"\s*:\s*"[^"]*"'), '"token":"[REDACTED]"')
              .replaceAll(RegExp(r'"refreshToken"\s*:\s*"[^"]*"'), '"refreshToken":"[REDACTED]"');
          debugPrint(redacted);
        },
      ));
    }
  }

  final AppConfig config;
  final SecureStorage _secureStorage;
  final Dio dio;

  Never mapError(Object error) {
    if (error is DioException) {
      final status = error.response?.statusCode;
      final msg = _messageFrom(error);
      if (status == 401) throw UnauthorizedException(msg);
      if (status == 404) throw NotFoundException(msg);
      throw NetworkException(msg, cause: error);
    }
    if (error is AppException) throw error;
    throw AppException('Something went wrong. Please try again.', cause: error);
  }

  String _messageFrom(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) return data['message'] as String;
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection is slow. Please try again.';
      case DioExceptionType.connectionError:
        return 'Could not connect. Check your internet connection.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}

class ApiEndpoints {
  const ApiEndpoints._();
  static const login = '/auth/login';
  static const register = '/auth/register';
  static const refresh = '/auth/refresh';
  static const me = '/users/me';
  static const firstAid = '/first-aid';
  static String firstAidById(String id) => '/first-aid/$id';
  static const aiConversations = '/ai/conversations';
  static String aiMessages(String id) => '/ai/conversations/$id/messages';
  static const hospitals = '/hospitals';
}
