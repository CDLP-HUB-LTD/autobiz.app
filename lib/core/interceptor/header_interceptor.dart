import 'dart:async';

import 'package:autobiz_app/data/local_data_storage.dart';
import 'package:dio/dio.dart';
import 'package:autobiz_app/core/config/exception/logger.dart';

class HeaderInterCeptor extends Interceptor {
  HeaderInterCeptor({required this.dio, required this.secureStorage});
  final Dio dio;
  final SecureStorage secureStorage;

  // Updated auth routes - endpoints that don't require authentication
  final _authRoutes = [
    '/autobizapp_mobile.php', // Login endpoint
    '/register',
    '/auth/create-pin',
    '/resendtoken',
    '/auth/verify-reset-otp',
    '/auth/forgot-password',
    '/auth/reset-password',
    '/auth/verify-signup-otp',
  ];

  @override
  FutureOr<dynamic> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final apiKey = await secureStorage.getUserApiKey();

      debugLog('[TOKEN]$apiKey');

      // Add API key to headers if available and not an auth route
      if (apiKey != null && apiKey.isNotEmpty && !_isAuthRoute(options.path)) {
        options.headers['Authorization'] = apiKey;
        debugLog('✅ Authorization header added');
      } else if (_isAuthRoute(options.path)) {
        debugLog('🔓 Auth route - no token required');
      } else {
        debugLog('⚠️ No API key available');
      }
    } catch (e) {
      debugLog('❌ Error getting API key: $e');
    }

    debugLog('[URL]${options.uri}');
    debugLog('[BODY] ${options.data}');
    debugLog('[METHOD] ${options.method}');
    debugLog('[QUERIES]${options.queryParameters}');
    debugLog('[HEADERS]${options.headers}');

    handler.next(options);
    return options;
  }

  @override
  FutureOr<dynamic> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Enhanced error logging
    debugLog('[ERROR] URL: ${err.requestOptions.uri}');
    debugLog('[ERROR] Type: ${err.type}');
    debugLog('[ERROR] Message: ${err.message}');
    debugLog('[ERROR] Response: ${err.response}');
    debugLog('[ERROR] Response Status: ${err.response?.statusCode}');
    debugLog('[ERROR] Response Data: ${err.response?.data}');

    // Handle authentication errors
    if (err.response?.statusCode == 401 || err.response?.statusCode == 403) {
      if (!_isAuthRoute(err.requestOptions.path)) {
        debugLog('🔒 Authentication required - redirecting to login');
        // Clear stored API key if it's invalid
        await secureStorage.clearUserApiKey();
        // You can emit an event here to redirect to login screen
      }
    }

    handler.next(err);
    return err;
  }

  @override
  FutureOr<dynamic> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    debugLog(
      '[RESPONSE FROM ${response.requestOptions.path}]: ${response.data}',
    );
    handler.next(response);
    return response;
  }

  // Helper method to check if route requires authentication
  bool _isAuthRoute(String path) {
    return _authRoutes.any((route) => path.contains(route));
  }
}

Future<void> handleError(
  ErrorInterceptorHandler handler,
  DioException err,
  Dio dio,
) async {
  final opts = Options(
    method: err.requestOptions.method,
    headers: err.requestOptions.headers,
  );
  final cloneReq = await dio.request<Map<String, dynamic>?>(
    err.requestOptions.path,
    options: opts,
    data: err.requestOptions.data,
    queryParameters: err.requestOptions.queryParameters,
  );

  return handler.resolve(cloneReq);
}
