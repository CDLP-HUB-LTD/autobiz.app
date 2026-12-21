import 'package:autobiz_app/core/config/env/base_env.dart';
import 'package:autobiz_app/core/config/env/prod_env.dart';
import 'package:autobiz_app/core/config/exception/logger.dart';
import 'package:autobiz_app/core/interceptor/header_interceptor.dart';
import 'package:autobiz_app/data/local_data_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const autobizMobileEndpoint = 'autobizapp_mobile.php';

final apiDioProvider = Provider<Dio>((ref) {
  final env = switch (F.appFlavor) {
    Flavor.prod => ProdEnv(),
  };
  final dio = Dio(
    BaseOptions(
      baseUrl: env.baseUrl,
      headers: {'Content-Type': 'application/json'},
      validateStatus: (status) =>
          status != null && ((status >= 200 && status < 300) || status == 400),
    ),
  );
  dio.interceptors.add(
    HeaderInterCeptor(dio: dio, secureStorage: ref.read(localStorageProvider)),
  );
  dio.interceptors.add(
    LogInterceptor(
      requestHeader: false,
      requestBody: false,
      responseHeader: false,
      responseBody: false,
      logPrint: (value) => debugLog('API: $value'),
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});
