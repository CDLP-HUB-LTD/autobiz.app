import 'dart:async';

import 'package:autobiz_app/data/local_data_storage.dart';
import 'package:dio/dio.dart';
import 'package:autobiz_app/core/config/exception/logger.dart';

class HeaderInterCeptor extends Interceptor {
  HeaderInterCeptor({required this.dio, required this.secureStorage});
  final Dio dio;
  final SecureStorage secureStorage;

  // Auth routes that don't require authentication
  final _authRoutes = [
    '/register',
    '/auth/create-pin',
    '/resendtoken',
    '/auth/verify-reset-otp',
    '/auth/forgot-password',
    '/auth/reset-password',
    '/auth/verify-signup-otp',
  ];

  // Commands that don't require authentication (for /autobizapp_mobile.php)
  final _unauthenticatedCommands = [
    'autobiz_register',
    'autobiz_login',
    'login',
    'register',
    'website_contact_info',
    'get_current_unit_rate',
    'forgot_password',
    'resend_otp',
    'verify_mobile_email',
    'verify_otp',
    'change_password',
    // Add other commands that don't need user auth
  ];

  static const _publicWebsiteCommands = {
    'country',
    'states',
    'cities',
    'security_questions',
    'findus',
    'faq_list',
    'get_page_description',
    'get_all_page_descriptions',
    'get_domain_link',
    'config_brand',
  };

  // Commands that require the hardcoded Bearer token
  final _systemTokenCommands = [
    'autobiz_register',
    'forgot_password',
    'resend_otp',
    'verify_mobile_email',
    'change_password',
  ];

  // Hardcoded Bearer token from working Postman request
  static const String _systemBearerToken =
      'iiWhnUOyeET6jCJ8KlnmYmQs13Rj1hImH3CnUJCts7qcSY4YQAIKfJ2zlD4FRCc9V8lHFGNU64D7ORVDzDtNIa1mukNySvzX89qjU3FaU3mr1IQR1yYf9A45efaI7EaQ';

  bool _isPublicWebsiteCommand(Object? data) =>
      data is Map<String, dynamic> &&
      data['process'] == 'au_mobile_website' &&
      _publicWebsiteCommands.contains(data['cmd']);

  // Determines if the request needs user authentication
  bool _needsUserAuthentication(RequestOptions options) {
    // Check if the path matches any of the unauthenticated routes
    if (_authRoutes.any((route) => options.path.contains(route))) {
      return false;
    }

    // Check if the command in data matches any unauthenticated commands
    if (options.data is Map<String, dynamic>) {
      final cmd = options.data['cmd'];
      if (_unauthenticatedCommands.contains(cmd) ||
          _isPublicWebsiteCommand(options.data)) {
        return false;
      }
    }

    return true;
  }

  // Determines if the request needs system Bearer token
  bool _needsSystemToken(RequestOptions options) {
    if (options.data is Map<String, dynamic>) {
      final cmd = options.data['cmd'];
      if (cmd != null && _systemTokenCommands.contains(cmd)) {
        return true;
      }
    }
    return false;
  }

  @override
  FutureOr<dynamic> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final isPublicWebsiteCommand = _isPublicWebsiteCommand(options.data);
      final userApiKey = isPublicWebsiteCommand
          ? null
          : await secureStorage.getUserApiKey();

      // Check authentication requirements
      bool needsUserAuth = _needsUserAuthentication(options);
      bool needsSystemToken = _needsSystemToken(options);

      // Set base headers to match working Postman request
      if (options.data is FormData) {
        options.contentType = Headers.multipartFormDataContentType;
      } else {
        options.contentType = Headers.jsonContentType;
      }
      options.headers['User-Agent'] = 'PostmanRuntime/7.45.0';

      // Update session cookie (you may need to make this dynamic)
      if (!isPublicWebsiteCommand) {
        options.headers['Cookie'] = 'sec_session_id=m9a7r25vcndgo0r01etoqurfhg';
      }

      // Handle Authorization header
      if (needsSystemToken) {
        // Use hardcoded system token for registration, forgot password, etc.
        options.headers['Authorization'] = 'Bearer $_systemBearerToken';
        debugLog(
          '✅ System Bearer token added for cmd: ${options.data?['cmd']}',
        );
      } else if (needsUserAuth &&
          options.headers.containsKey('Authorization')) {
        // Keep the explicit credential used to validate a biometric sign-in.
      } else if (needsUserAuth && userApiKey != null && userApiKey.isNotEmpty) {
        // Use user's token for authenticated requests
        options.headers['Authorization'] = 'Bearer $userApiKey';
        debugLog('✅ User Authorization header added');
      } else if (!needsUserAuth && !needsSystemToken) {
        debugLog('🔓 No authentication required');
      } else {
        debugLog('⚠️ No API key available for authenticated request');
      }

      // Debug command being sent
      if (options.data is Map<String, dynamic>) {
        final cmd = options.data['cmd'];
        debugLog('[COMMAND] $cmd');
        debugLog(
          '[SYSTEM_TOKEN_REQUIRED] ${_systemTokenCommands.contains(cmd)}',
        );
        debugLog('[USER_AUTH_REQUIRED] $needsUserAuth');
      }
    } catch (e) {
      debugLog('❌ Error in HeaderInterceptor: $e');
    }

    // Debug logging
    debugLog('[URL] ${options.uri}');
    debugLog('[METHOD] ${options.method}');
    // Do not log headers or request bodies: they can contain credentials,
    // bearer tokens, and personal information.
    debugLog('[QUERIES] ${options.queryParameters}');

    handler.next(options);
    return options;
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugLog('[RESPONSE_STATUS] ${response.statusCode}');
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugLog('[ERROR] ${err.message}');
    debugLog('[ERROR_STATUS] ${err.response?.statusCode}');
    super.onError(err, handler);
  }
}
