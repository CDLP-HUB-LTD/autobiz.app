import 'package:autobiz_app/data/local_data_storage.dart';
import 'package:dio/dio.dart';

class HeaderInterCeptor extends Interceptor {
  HeaderInterCeptor({required this.secureStorage});
  final SecureStorage secureStorage;

  static const _publicAuth = {
    'autobiz_register',
    'autobiz_login',
    'forgot_password',
    'resend_otp',
    'verify_mobile_email',
    'change_password',
  };
  static const _publicWebsite = {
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
    'website_contact_info',
    'get_current_unit_rate',
  };

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final data = options.data;
    options.contentType = data is FormData
        ? Headers.multipartFormDataContentType
        : Headers.jsonContentType;
    final public =
        data is Map &&
        ((data['process'] == 'au_mobile_auth' &&
                _publicAuth.contains(data['cmd'])) ||
            (data['process'] == 'au_mobile_website' &&
                _publicWebsite.contains(data['cmd'])));
    // A biometric session check can supply its own credential.
    if (!public && !options.headers.containsKey('Authorization')) {
      try {
        final token = await secureStorage.getUserApiKey();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
      } catch (_) {
        handler.reject(
          DioException(
            requestOptions: options,
            message: 'Could not read your session. Please sign in again.',
          ),
        );
        return;
      }
    }
    handler.next(options);
  }
}
