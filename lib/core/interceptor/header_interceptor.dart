// import 'dart:async';
// import 'dart:convert';

// import 'package:autobiz_app/data/local_data_storage.dart';
// import 'package:dio/dio.dart';
// import 'package:autobiz_app/core/config/exception/logger.dart';

// class HeaderInterCeptor extends Interceptor {
//   HeaderInterCeptor({required this.dio, required this.secureStorage});
//   final Dio dio;
//   final SecureStorage secureStorage;

//   // Auth routes that don't require authentication
//   final _authRoutes = [
//     '/register',
//     '/auth/create-pin',
//     '/resendtoken',
//     '/auth/verify-reset-otp',
//     '/auth/forgot-password',
//     '/auth/reset-password',
//     '/auth/verify-signup-otp',
//   ];

//   // Commands that don't require authentication (for /autobizapp_mobile.php)
//   final _unauthenticatedCommands = [
//     'login',
//     'register',
//     'forgot_password',
//     'verify_otp',
//     'resend_otp',
//     // Add other commands that don't need auth
//   ];

//   @override
//   FutureOr<dynamic> onRequest(
//     RequestOptions options,
//     RequestInterceptorHandler handler,
//   ) async {
//     try {
//       final apiKey = await secureStorage.getUserApiKey();

//       debugLog('[TOKEN]$apiKey');

//       // Check if this request needs authentication
//       bool needsAuth = _needsAuthentication(options);

//       if (apiKey != null && apiKey.isNotEmpty && needsAuth) {
//         options.headers['Authorization'] = apiKey;
//         debugLog('✅ Authorization header added');

//         // ✅ COMPREHENSIVE debugging for get_connected_website requests
//         if (options.data is Map<String, dynamic> &&
//             options.data['cmd'] == 'get_connected_website') {
//           debugLog('=== COMPREHENSIVE REQUEST DEBUG ===');
//           debugLog('🔑 EXACT TOKEN: "$apiKey"');
//           debugLog('🔑 TOKEN LENGTH: ${apiKey.length}');
//           debugLog('🔑 TOKEN BYTES: ${apiKey.codeUnits}');
//           debugLog('📝 EXACT REQUEST BODY: ${options.data}');
//           debugLog('📝 BODY JSON STRING: ${jsonEncode(options.data)}');
//           debugLog('🌐 EXACT URL: "${options.uri}"');
//           debugLog('📋 ALL HEADERS:');
//           options.headers.forEach((key, value) {
//             debugLog('   $key: "$value"');
//           });
//           debugLog('🔧 METHOD: ${options.method}');
//           debugLog('🔧 CONTENT-TYPE: ${options.contentType}');
//           debugLog('🔧 RESPONSE TYPE: ${options.responseType}');
//           debugLog('🔧 QUERY PARAMS: ${options.queryParameters}');
//           debugLog('🔧 PATH: ${options.path}');
//           debugLog('🔧 BASE URL: ${options.baseUrl}');
//           debugLog('🔧 CONNECT TIMEOUT: ${options.connectTimeout}');
//           debugLog('🔧 RECEIVE TIMEOUT: ${options.receiveTimeout}');
//           debugLog('🔧 SEND TIMEOUT: ${options.sendTimeout}');
//           debugLog('🔧 FOLLOW REDIRECTS: ${options.followRedirects}');
//           debugLog('=====================================');

//           // Generate curl command for exact reproduction
//           String curlCommand = 'curl -X ${options.method} ';
//           curlCommand += '"${options.uri}" ';
//           options.headers.forEach((key, value) {
//             curlCommand += '-H "$key: $value" ';
//           });
//           if (options.data != null) {
//             curlCommand += '-d \'${jsonEncode(options.data)}\' ';
//           }
//           debugLog('🖥️ EQUIVALENT CURL COMMAND:');
//           debugLog(curlCommand);
//           debugLog('=====================================');
//         }
//       } else if (!needsAuth) {
//         debugLog('🔓 Unauthenticated request - no token required');
//       } else {
//         debugLog('⚠️ No API key available');
//       }
//     } catch (e) {
//       debugLog('❌ Error getting API key: $e');
//     }

//     debugLog('[URL]${options.uri}');
//     debugLog('[BODY] ${options.data}');
//     debugLog('[METHOD] ${options.method}');
//     debugLog('[QUERIES]${options.queryParameters}');
//     debugLog('[HEADERS]${options.headers}');

//     handler.next(options);
//     return options;
//   }

//   @override
//   FutureOr<dynamic> onError(
//     DioException err,
//     ErrorInterceptorHandler handler,
//   ) async {
//     // Enhanced error logging
//     debugLog('[ERROR] URL: ${err.requestOptions.uri}');
//     debugLog('[ERROR] Type: ${err.type}');
//     debugLog('[ERROR] Message: ${err.message}');
//     debugLog('[ERROR] Response: ${err.response}');
//     debugLog('[ERROR] Response Status: ${err.response?.statusCode}');
//     debugLog('[ERROR] Response Data: ${err.response?.data}');

//     // Enhanced debugging for get_connected_website errors
//     if (err.requestOptions.data is Map<String, dynamic> &&
//         err.requestOptions.data['cmd'] == 'get_connected_website') {
//       debugLog('=== GET_CONNECTED_WEBSITE ERROR DEBUG ===');
//       debugLog('❌ Error Type: ${err.type}');
//       debugLog('❌ Status Code: ${err.response?.statusCode}');
//       debugLog('❌ Error Response: ${err.response?.data}');

//       if (err.response?.data is Map<String, dynamic>) {
//         final data = err.response!.data as Map<String, dynamic>;
//         debugLog('❌ Server Message: ${data['server_message']}');
//         debugLog('❌ Status: ${data['status']}');
//         debugLog('❌ Data Field: ${data['data']}');
//         debugLog('❌ Data Result Field: ${data['data_result']}');
//       }
//       debugLog('=======================================');
//     }

//     // Handle authentication errors
//     if (err.response?.statusCode == 401 || err.response?.statusCode == 403) {
//       if (_needsAuthentication(err.requestOptions)) {
//         debugLog('🔒 Authentication required - redirecting to login');
//         // Clear stored API key if it's invalid
//         //  await secureStorage.clearUserApiKey();
//         // You can emit an event here to redirect to login screen
//       }
//     }

//     handler.next(err);
//     return err;
//   }

//   @override
//   FutureOr<dynamic> onResponse(
//     Response<dynamic> response,
//     ResponseInterceptorHandler handler,
//   ) {
//     // Enhanced response debugging for get_connected_website
//     if (response.requestOptions.data is Map<String, dynamic> &&
//         response.requestOptions.data['cmd'] == 'get_connected_website') {
//       debugLog('=== COMPREHENSIVE RESPONSE DEBUG ===');
//       debugLog('📥 HTTP STATUS: ${response.statusCode}');
//       debugLog('📥 STATUS TEXT: ${response.statusMessage}');
//       debugLog(
//         '📥 RESPONSE SIZE: ${response.data.toString().length} characters',
//       );
//       debugLog('📥 RAW RESPONSE DATA: ${response.data}');
//       debugLog('📥 RESPONSE TYPE: ${response.data.runtimeType}');

//       // Log all response headers
//       debugLog('📥 ALL RESPONSE HEADERS:');
//       response.headers.forEach((name, values) {
//         debugLog('   $name: ${values.join(', ')}');
//       });

//       if (response.data is Map<String, dynamic>) {
//         final data = response.data as Map<String, dynamic>;
//         debugLog('📥 PARSED RESPONSE FIELDS:');
//         data.forEach((key, value) {
//           debugLog('   $key: $value (${value.runtimeType})');
//         });

//         // Special attention to the data field
//         if (data.containsKey('data')) {
//           debugLog('🔍 DETAILED DATA FIELD ANALYSIS:');
//           debugLog('   Type: ${data['data'].runtimeType}');
//           debugLog('   Content: ${data['data']}');
//           if (data['data'] is List) {
//             final list = data['data'] as List;
//             debugLog('   List Length: ${list.length}');
//             for (int i = 0; i < list.length; i++) {
//               debugLog('   Item $i: ${list[i]} (${list[i].runtimeType})');
//             }
//           }
//         }
//       }

//       // Log request-response timing
//       debugLog('⏱️ REQUEST TIMESTAMP: ${DateTime.now().toIso8601String()}');
//       debugLog('=====================================');
//     }

//     debugLog(
//       '[RESPONSE FROM ${response.requestOptions.path}]: ${response.data}',
//     );
//     handler.next(response);
//     return response;
//   }

//   // Helper method to determine if a request needs authentication
//   bool _needsAuthentication(RequestOptions options) {
//     // Check if it's a general auth route (non-autobizapp_mobile.php)
//     if (_authRoutes.any((route) => options.path.contains(route))) {
//       return false;
//     }

//     // For /autobizapp_mobile.php, check the command in the request body
//     if (options.path.contains('/autobizapp_mobile.php')) {
//       if (options.data is Map<String, dynamic>) {
//         final cmd = options.data['cmd'] as String?;

//         // Check if this command requires authentication
//         if (cmd != null && _unauthenticatedCommands.contains(cmd)) {
//           return false; // This command doesn't need auth
//         }
//       }

//       // Default: autobizapp_mobile.php requests need authentication
//       return true;
//     }

//     // All other routes need authentication by default
//     return true;
//   }
// }

// Future<void> handleError(
//   ErrorInterceptorHandler handler,
//   DioException err,
//   Dio dio,
// ) async {
//   final opts = Options(
//     method: err.requestOptions.method,
//     headers: err.requestOptions.headers,
//   );
//   final cloneReq = await dio.request<Map<String, dynamic>?>(
//     err.requestOptions.path,
//     options: opts,
//     data: err.requestOptions.data,
//     queryParameters: err.requestOptions.queryParameters,
//   );

//   return handler.resolve(cloneReq);
// // }
// import 'dart:async';
// import 'dart:convert';

// import 'package:autobiz_app/data/local_data_storage.dart';
// import 'package:dio/dio.dart';
// import 'package:autobiz_app/core/config/exception/logger.dart';

// class HeaderInterCeptor extends Interceptor {
//   HeaderInterCeptor({required this.dio, required this.secureStorage});
//   final Dio dio;
//   final SecureStorage secureStorage;

//   // Auth routes that don't require authentication
//   final _authRoutes = [
//     '/register',
//     '/auth/create-pin',
//     '/resendtoken',
//     '/auth/verify-reset-otp',
//     '/auth/forgot-password',
//     '/auth/reset-password',
//     '/auth/verify-signup-otp',
//   ];

//   // Commands that don't require authentication (for /autobizapp_mobile.php)
//   final _unauthenticatedCommands = [
//     'login',
//     'register',
//     'forgot_password',
//     'verify_otp',
//     'resend_otp',
//     // Add other commands that don't need auth
//   ];

//   @override
//   FutureOr<dynamic> onRequest(
//     RequestOptions options,
//     RequestInterceptorHandler handler,
//   ) async {
//     try {
//       final apiKey = await secureStorage.getUserApiKey();

//       debugLog('[TOKEN]$apiKey');

//       // Check if this request needs authentication
//       bool needsAuth = _needsAuthentication(options);

//       if (apiKey != null && apiKey.isNotEmpty && needsAuth) {
//         options.headers['Authorization'] = apiKey;

//         // ✅ ADD USER-AGENT to match Postman exactly
//         options.headers['User-Agent'] = 'PostmanRuntime/7.45.0';

//         debugLog('✅ Authorization header added');
//         debugLog('✅ User-Agent header added: PostmanRuntime/7.45.0');

//         // COMPREHENSIVE debugging for get_connected_website requests
//         if (options.data is Map<String, dynamic> &&
//             options.data['cmd'] == 'get_connected_website') {
//           debugLog('=== COMPREHENSIVE REQUEST DEBUG ===');
//           debugLog('🔑 EXACT TOKEN: "$apiKey"');
//           debugLog('🔑 TOKEN LENGTH: ${apiKey.length}');
//           debugLog('🔑 TOKEN BYTES: ${apiKey.codeUnits}');
//           debugLog('📝 EXACT REQUEST BODY: ${options.data}');
//           debugLog('📝 BODY JSON STRING: ${jsonEncode(options.data)}');
//           debugLog('🌐 EXACT URL: "${options.uri}"');
//           debugLog('📋 ALL HEADERS:');
//           options.headers.forEach((key, value) {
//             debugLog('   $key: "$value"');
//           });
//           debugLog('🔧 METHOD: ${options.method}');
//           debugLog('🔧 CONTENT-TYPE: ${options.contentType}');
//           debugLog('🔧 RESPONSE TYPE: ${options.responseType}');
//           debugLog('🔧 QUERY PARAMS: ${options.queryParameters}');
//           debugLog('🔧 PATH: ${options.path}');
//           debugLog('🔧 BASE URL: ${options.baseUrl}');
//           debugLog('🔧 CONNECT TIMEOUT: ${options.connectTimeout}');
//           debugLog('🔧 RECEIVE TIMEOUT: ${options.receiveTimeout}');
//           debugLog('🔧 SEND TIMEOUT: ${options.sendTimeout}');
//           debugLog('🔧 FOLLOW REDIRECTS: ${options.followRedirects}');
//           debugLog('=====================================');

//           // Generate curl command for exact reproduction
//           String curlCommand = 'curl -X ${options.method} ';
//           curlCommand += '"${options.uri}" ';
//           options.headers.forEach((key, value) {
//             curlCommand += '-H "$key: $value" ';
//           });
//           if (options.data != null) {
//             curlCommand += '-d \'${jsonEncode(options.data)}\' ';
//           }
//           debugLog('🖥️ EQUIVALENT CURL COMMAND:');
//           debugLog(curlCommand);
//           debugLog('=====================================');
//         }
//       } else if (!needsAuth) {
//         debugLog('🔓 Unauthenticated request - no token required');
//       } else {
//         debugLog('⚠️ No API key available');
//       }
//     } catch (e) {
//       debugLog('❌ Error getting API key: $e');
//     }

//     debugLog('[URL]${options.uri}');
//     debugLog('[BODY] ${options.data}');
//     debugLog('[METHOD] ${options.method}');
//     debugLog('[QUERIES]${options.queryParameters}');
//     debugLog('[HEADERS]${options.headers}');

//     handler.next(options);
//     return options;
//   }

//   @override
//   FutureOr<dynamic> onError(
//     DioException err,
//     ErrorInterceptorHandler handler,
//   ) async {
//     // Enhanced error logging
//     debugLog('[ERROR] URL: ${err.requestOptions.uri}');
//     debugLog('[ERROR] Type: ${err.type}');
//     debugLog('[ERROR] Message: ${err.message}');
//     debugLog('[ERROR] Response: ${err.response}');
//     debugLog('[ERROR] Response Status: ${err.response?.statusCode}');
//     debugLog('[ERROR] Response Data: ${err.response?.data}');

//     // Enhanced debugging for get_connected_website errors
//     if (err.requestOptions.data is Map<String, dynamic> &&
//         err.requestOptions.data['cmd'] == 'get_connected_website') {
//       debugLog('=== GET_CONNECTED_WEBSITE ERROR DEBUG ===');
//       debugLog('❌ Error Type: ${err.type}');
//       debugLog('❌ Status Code: ${err.response?.statusCode}');
//       debugLog('❌ Error Response: ${err.response?.data}');

//       if (err.response?.data is Map<String, dynamic>) {
//         final data = err.response!.data as Map<String, dynamic>;
//         debugLog('❌ Server Message: ${data['server_message']}');
//         debugLog('❌ Status: ${data['status']}');
//         debugLog('❌ Data Field: ${data['data']}');
//         debugLog('❌ Data Result Field: ${data['data_result']}');
//       }
//       debugLog('=======================================');
//     }

//     // Handle authentication errors
//     if (err.response?.statusCode == 401 || err.response?.statusCode == 403) {
//       if (_needsAuthentication(err.requestOptions)) {
//         debugLog('🔒 Authentication required - redirecting to login');
//         // Clear stored API key if it's invalid
//         //  await secureStorage.clearUserApiKey();
//         // You can emit an event here to redirect to login screen
//       }
//     }

//     handler.next(err);
//     return err;
//   }

//   @override
//   FutureOr<dynamic> onResponse(
//     Response<dynamic> response,
//     ResponseInterceptorHandler handler,
//   ) {
//     // Enhanced response debugging for get_connected_website
//     if (response.requestOptions.data is Map<String, dynamic> &&
//         response.requestOptions.data['cmd'] == 'get_connected_website') {
//       debugLog('=== COMPREHENSIVE RESPONSE DEBUG ===');
//       debugLog('📥 HTTP STATUS: ${response.statusCode}');
//       debugLog('📥 STATUS TEXT: ${response.statusMessage}');
//       debugLog(
//         '📥 RESPONSE SIZE: ${response.data.toString().length} characters',
//       );
//       debugLog('📥 RAW RESPONSE DATA: ${response.data}');
//       debugLog('📥 RESPONSE TYPE: ${response.data.runtimeType}');

//       // Log all response headers
//       debugLog('📥 ALL RESPONSE HEADERS:');
//       response.headers.forEach((name, values) {
//         debugLog('   $name: ${values.join(', ')}');
//       });

//       if (response.data is Map<String, dynamic>) {
//         final data = response.data as Map<String, dynamic>;
//         debugLog('📥 PARSED RESPONSE FIELDS:');
//         data.forEach((key, value) {
//           debugLog('   $key: $value (${value.runtimeType})');
//         });

//         // Special attention to the data field
//         if (data.containsKey('data')) {
//           debugLog('🔍 DETAILED DATA FIELD ANALYSIS:');
//           debugLog('   Type: ${data['data'].runtimeType}');
//           debugLog('   Content: ${data['data']}');
//           if (data['data'] is List) {
//             final list = data['data'] as List;
//             debugLog('   List Length: ${list.length}');
//             for (int i = 0; i < list.length; i++) {
//               debugLog('   Item $i: ${list[i]} (${list[i].runtimeType})');
//             }
//           }
//         }
//       }

//       // Log request-response timing
//       debugLog('⏱️ REQUEST TIMESTAMP: ${DateTime.now().toIso8601String()}');
//       debugLog('=====================================');
//     }

//     debugLog(
//       '[RESPONSE FROM ${response.requestOptions.path}]: ${response.data}',
//     );
//     handler.next(response);
//     return response;
//   }

//   // Helper method to determine if a request needs authentication
//   bool _needsAuthentication(RequestOptions options) {
//     // Check if it's a general auth route (non-autobizapp_mobile.php)
//     if (_authRoutes.any((route) => options.path.contains(route))) {
//       return false;
//     }

//     // For /autobizapp_mobile.php, check the command in the request body
//     if (options.path.contains('/autobizapp_mobile.php')) {
//       if (options.data is Map<String, dynamic>) {
//         final cmd = options.data['cmd'] as String?;

//         // Check if this command requires authentication
//         if (cmd != null && _unauthenticatedCommands.contains(cmd)) {
//           return false; // This command doesn't need auth
//         }
//       }

//       // Default: autobizapp_mobile.php requests need authentication
//       return true;
//     }

//     // All other routes need authentication by default
//     return true;
//   }
// }

// Future<void> handleError(
//   ErrorInterceptorHandler handler,
//   DioException err,
//   Dio dio,
// ) async {
//   final opts = Options(
//     method: err.requestOptions.method,
//     headers: err.requestOptions.headers,
//   );
//   final cloneReq = await dio.request<Map<String, dynamic>?>(
//     err.requestOptions.path,
//     options: opts,
//     data: err.requestOptions.data,
//     queryParameters: err.requestOptions.queryParameters,
//   );

//   return handler.resolve(cloneReq);
// }
import 'dart:async';
import 'dart:convert';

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
    'login',
    'register',
    'forgot_password',
    'verify_otp',
    'resend_otp',
    // Add other commands that don't need auth
  ];

  @override
  FutureOr<dynamic> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final apiKey = await secureStorage.getUserApiKey();

      debugLog('[TOKEN]$apiKey');

      // Check if this request needs authentication
      bool needsAuth = _needsAuthentication(options);

      if (apiKey != null && apiKey.isNotEmpty && needsAuth) {
        options.headers['Authorization'] = 'Bearer $apiKey';

        // ✅ ADD USER-AGENT to match Postman exactly
        options.headers['User-Agent'] = 'PostmanRuntime/7.45.0';

        // ✅ ADD COOKIE for session authentication (MANUALLY ADDED)
        options.headers['Cookie'] = 'sec_session_id=1h5tkgdqv387assut4p9g4sfos';

        debugLog('✅ Authorization header added');
        debugLog('✅ User-Agent header added: PostmanRuntime/7.45.0');
        debugLog(
          '✅ Cookie header added: sec_session_id=1h5tkgdqv387assut4p9g4sfos',
        );

        // COMPREHENSIVE debugging for get_connected_website requests
        if (options.data is Map<String, dynamic> &&
            options.data['cmd'] == 'get_connected_website') {
          debugLog('=== COMPREHENSIVE REQUEST DEBUG ===');
          debugLog('🔑 EXACT TOKEN: "$apiKey"');
          debugLog('🔑 TOKEN LENGTH: ${apiKey.length}');
          debugLog('🔑 TOKEN BYTES: ${apiKey.codeUnits}');
          debugLog('📝 EXACT REQUEST BODY: ${options.data}');
          debugLog('📝 BODY JSON STRING: ${jsonEncode(options.data)}');
          debugLog('🌐 EXACT URL: "${options.uri}"');
          debugLog('📋 ALL HEADERS:');
          options.headers.forEach((key, value) {
            debugLog('   $key: "$value"');
          });
          debugLog('🔧 METHOD: ${options.method}');
          debugLog('🔧 CONTENT-TYPE: ${options.contentType}');
          debugLog('🔧 RESPONSE TYPE: ${options.responseType}');
          debugLog('🔧 QUERY PARAMS: ${options.queryParameters}');
          debugLog('🔧 PATH: ${options.path}');
          debugLog('🔧 BASE URL: ${options.baseUrl}');
          debugLog('🔧 CONNECT TIMEOUT: ${options.connectTimeout}');
          debugLog('🔧 RECEIVE TIMEOUT: ${options.receiveTimeout}');
          debugLog('🔧 SEND TIMEOUT: ${options.sendTimeout}');
          debugLog('🔧 FOLLOW REDIRECTS: ${options.followRedirects}');
          debugLog('=====================================');

          // Generate curl command for exact reproduction
          String curlCommand = 'curl -X ${options.method} ';
          curlCommand += '"${options.uri}" ';
          options.headers.forEach((key, value) {
            curlCommand += '-H "$key: $value" ';
          });
          if (options.data != null) {
            curlCommand += '-d \'${jsonEncode(options.data)}\' ';
          }
          debugLog('🖥️ EQUIVALENT CURL COMMAND:');
          debugLog(curlCommand);
          debugLog('=====================================');
        }
      } else if (!needsAuth) {
        debugLog('🔓 Unauthenticated request - no token required');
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

    // Enhanced debugging for get_connected_website errors
    if (err.requestOptions.data is Map<String, dynamic> &&
        err.requestOptions.data['cmd'] == 'get_connected_website') {
      debugLog('=== GET_CONNECTED_WEBSITE ERROR DEBUG ===');
      debugLog('❌ Error Type: ${err.type}');
      debugLog('❌ Status Code: ${err.response?.statusCode}');
      debugLog('❌ Error Response: ${err.response?.data}');

      if (err.response?.data is Map<String, dynamic>) {
        final data = err.response!.data as Map<String, dynamic>;
        debugLog('❌ Server Message: ${data['server_message']}');
        debugLog('❌ Status: ${data['status']}');
        debugLog('❌ Data Field: ${data['data']}');
        debugLog('❌ Data Result Field: ${data['data_result']}');
      }
      debugLog('=======================================');
    }

    // Handle authentication errors
    if (err.response?.statusCode == 401 || err.response?.statusCode == 403) {
      if (_needsAuthentication(err.requestOptions)) {
        debugLog('🔒 Authentication required - redirecting to login');
        // Clear stored API key if it's invalid
        //  await secureStorage.clearUserApiKey();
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
    // Enhanced response debugging for get_connected_website
    if (response.requestOptions.data is Map<String, dynamic> &&
        response.requestOptions.data['cmd'] == 'get_connected_website') {
      debugLog('=== COMPREHENSIVE RESPONSE DEBUG ===');
      debugLog('📥 HTTP STATUS: ${response.statusCode}');
      debugLog('📥 STATUS TEXT: ${response.statusMessage}');
      debugLog(
        '📥 RESPONSE SIZE: ${response.data.toString().length} characters',
      );
      debugLog('📥 RAW RESPONSE DATA: ${response.data}');
      debugLog('📥 RESPONSE TYPE: ${response.data.runtimeType}');

      // Log all response headers
      debugLog('📥 ALL RESPONSE HEADERS:');
      response.headers.forEach((name, values) {
        debugLog('   $name: ${values.join(', ')}');
      });

      if (response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        debugLog('📥 PARSED RESPONSE FIELDS:');
        data.forEach((key, value) {
          debugLog('   $key: $value (${value.runtimeType})');
        });

        // Special attention to the data field
        if (data.containsKey('data')) {
          debugLog('🔍 DETAILED DATA FIELD ANALYSIS:');
          debugLog('   Type: ${data['data'].runtimeType}');
          debugLog('   Content: ${data['data']}');
          if (data['data'] is List) {
            final list = data['data'] as List;
            debugLog('   List Length: ${list.length}');
            for (int i = 0; i < list.length; i++) {
              debugLog('   Item $i: ${list[i]} (${list[i].runtimeType})');
            }
          }
        }
      }

      // Log request-response timing
      debugLog('⏱️ REQUEST TIMESTAMP: ${DateTime.now().toIso8601String()}');
      debugLog('=====================================');
    }

    debugLog(
      '[RESPONSE FROM ${response.requestOptions.path}]: ${response.data}',
    );
    handler.next(response);
    return response;
  }

  // Helper method to determine if a request needs authentication
  bool _needsAuthentication(RequestOptions options) {
    // Check if it's a general auth route (non-autobizapp_mobile.php)
    if (_authRoutes.any((route) => options.path.contains(route))) {
      return false;
    }

    // For /autobizapp_mobile.php, check the command in the request body
    if (options.path.contains('/autobizapp_mobile.php')) {
      if (options.data is Map<String, dynamic>) {
        final cmd = options.data['cmd'] as String?;

        // Check if this command requires authentication
        if (cmd != null && _unauthenticatedCommands.contains(cmd)) {
          return false; // This command doesn't need auth
        }
      }

      // Default: autobizapp_mobile.php requests need authentication
      return true;
    }

    // All other routes need authentication by default
    return true;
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
