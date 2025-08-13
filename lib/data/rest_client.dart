import 'package:autobiz_app/core/config/env/base_env.dart';
import 'package:autobiz_app/core/config/env/prod_env.dart';
import 'package:autobiz_app/core/interceptor/header_interceptor.dart';
import 'package:autobiz_app/data/local_data_storage.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_request.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'rest_client.g.dart';

@RestApi()
abstract class RestClient {
  factory RestClient(Dio dio, {String baseUrl}) = _RestClient;

  @POST('autobizapp_mobile.php') // ✅ CORRECT: This matches your confirmed URL
  Future<LoginScreenResponse> loginScreenRequest(
    @Body() LoginScreenRequest request,
  );
}

ProviderFamily<Dio, BaseEnv> _dio = Provider.family<Dio, BaseEnv>((ref, env) {
  final dio = Dio();
  dio.options.baseUrl =
      env.baseUrl; // ✅ FIXED: Use environment baseUrl instead of hardcoding
  // dio.options.baseUrl = 'https://abakon.onrender.com/api/users';

  dio.options.headers = {
    'Content-Type': 'application/json',
    // 'Authorization': 'Bearer ${ref.read(tokenProvider)}',
    // 'accept': 'application/json',
  };

  dio.interceptors.add(
    HeaderInterCeptor(
      dio: dio,
      secureStorage: ref.read(localStorageProvider),
      // onTokenExpired: () {
      //ref.read(logoutProvider.notifier).state = ActivityStatus.loggedOut;
      // },
    ),
  );
  return dio;
});

final restClientProvider = Provider((ref) {
  final env = switch (F.appFlavor) {
    Flavor.prod => ProdEnv(),
    // Flavor.staging => StagingEnv(),
    //Flavor.dev => DevEnv(),
  };
  return RestClient(ref.read(_dio.call(env)));
});
