// import 'package:autobiz_app/core/config/env/base_env.dart';
// import 'package:autobiz_app/core/config/env/prod_env.dart';
// import 'package:autobiz_app/core/interceptor/header_interceptor.dart';
// import 'package:autobiz_app/data/local_data_storage.dart';
// import 'package:autobiz_app/login_screen/presentation/model/login_screen_request.dart';
// import 'package:autobiz_app/login_screen/presentation/model/login_screen_response.dart'; // ✅ Add this import
// import 'package:autobiz_app/website_screen/buy_mtn_share_count/presentation/model/buy_mtn_share_count_request.dart';
// import 'package:autobiz_app/website_screen/buy_mtn_share_count/presentation/model/buy_mtn_share_count_response.dart';
// import 'package:autobiz_app/website_screen/deploy_backend/presentation/model/deploy_backened_request.dart';
// import 'package:autobiz_app/website_screen/deploy_backend/presentation/model/deploy_backened_response.dart';
// import 'package:autobiz_app/website_screen/deploy_frontend/presentation/model/deploy_frontend_request.dart';
// import 'package:autobiz_app/website_screen/deploy_frontend/presentation/model/deploy_frontend_response.dart';
// import 'package:autobiz_app/website_screen/get_current_unit/presentation/model/get_current_limit_request.dart';
// import 'package:autobiz_app/website_screen/get_current_unit/presentation/model/get_current_limit_response.dart';
// import 'package:autobiz_app/website_screen/presentation/model/get_connected_website_request.dart';
// import 'package:autobiz_app/website_screen/presentation/model/get_connected_website_response.dart';
// import 'package:dio/dio.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:retrofit/error_logger.dart';
// import 'package:retrofit/http.dart';

// part 'rest_client.g.dart';

// @RestApi()
// abstract class RestClient {
//   factory RestClient(Dio dio, {String baseUrl}) = _RestClient;

//   @POST('autobizapp_mobile.php')
//   Future<LoginScreenResponse> loginScreenRequest(
//     // ✅ FIXED: Changed from LoginScreenRequest to LoginScreenResponse
//     @Body() LoginScreenRequest request,
//   );

//   @POST('autobizapp_mobile.php')
//   Future<GetCurrentLimitResponse> getCurrentLimitRequest(
//     @Body() GetCurrentLimitRequest request,
//   );

//   @POST('autobizapp_mobile.php')
//   Future<DeployFrontendResponse> deployFrontendRequest(
//     @Body() DeployFrontendRequest request,
//   );

//   @POST('autobizapp_mobile.php')
//   Future<DeployBackendResponse> deployBackendRequest(
//     @Body() DeployBackendRequest request,
//   );

//   @POST('autobizapp_mobile.php')
//   Future<BuyMtnShareCountResponse> buyMtnShareCountRequest(
//     @Body() BuyMtnShareCountRequest request,
//   );

//   @POST('autobizapp_mobile.php')
//   Future<GetConnectedWebsiteResponse> getConnectedWebsiteRequest(
//     @Body() GetConnectedWebsiteRequest request,
//   );
// }

// ProviderFamily<Dio, BaseEnv> _dio = Provider.family<Dio, BaseEnv>((ref, env) {
//   final dio = Dio();
//   dio.options.baseUrl = env.baseUrl;

//   dio.options.headers = {'Content-Type': 'application/json'};

//   dio.interceptors.add(
//     HeaderInterCeptor(dio: dio, secureStorage: ref.read(localStorageProvider)),
//   );

//   // Optional: Add logging interceptor for debugging
//   dio.interceptors.add(
//     LogInterceptor(
//       requestBody: true,
//       responseBody: true,
//       logPrint: (object) => print('🌐 API: $object'),
//     ),
//   );

//   return dio;
// });

// ignore_for_file: avoid_print

// final restClientProvider = Provider((ref) {
//   final env = switch (F.appFlavor) {
//     Flavor.prod => ProdEnv(),
//     // Flavor.staging => StagingEnv(),
//     // Flavor.dev => DevEnv(),
//   };
//   return RestClient(ref.read(_dio.call(env)));
// });
import 'package:autobiz_app/complete_kyc/presentation/model/complete_kyc_request.dart';
import 'package:autobiz_app/complete_kyc/presentation/model/complete_kyc_response.dart';
import 'package:autobiz_app/core/config/env/base_env.dart';
import 'package:autobiz_app/core/config/env/prod_env.dart';
import 'package:autobiz_app/core/interceptor/header_interceptor.dart';
import 'package:autobiz_app/data/local_data_storage.dart';
import 'package:autobiz_app/generate_account/presentation/model/generate_account_number_request.dart';
import 'package:autobiz_app/generate_account/presentation/model/generate_account_number_response.dart';
import 'package:autobiz_app/hosting_screen/presentation/model/refresh_data_request.dart';
import 'package:autobiz_app/hosting_screen/presentation/model/refresh_data_response.dart';
import 'package:autobiz_app/login_screen/forgot_password/presentation/model/forgot_password_request.dart';
import 'package:autobiz_app/login_screen/forgot_password/presentation/model/forgot_password_response.dart';
import 'package:autobiz_app/login_screen/otp_screen/presentation/model/resend_otp_request.dart';
import 'package:autobiz_app/login_screen/otp_screen/presentation/model/resend_otp_response.dart';
import 'package:autobiz_app/login_screen/otp_screen/presentation/model/verify_email_request.dart';
import 'package:autobiz_app/login_screen/otp_screen/presentation/model/verify_email_response.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_request.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_response.dart';
import 'package:autobiz_app/login_screen/registration_screen/presentation/model/registration_screen_request.dart';
import 'package:autobiz_app/login_screen/registration_screen/presentation/model/registration_screen_response.dart';
import 'package:autobiz_app/login_screen/registration_screen/presentation/model/website_data_request.dart';
import 'package:autobiz_app/login_screen/registration_screen/presentation/model/website_data_response.dart';
import 'package:autobiz_app/login_screen/reset_password/presentation/model/reset_password_request.dart';
import 'package:autobiz_app/login_screen/reset_password/presentation/model/reset_password_response.dart';
import 'package:autobiz_app/transaction_screen/presentation/model/get_history_request.dart';
import 'package:autobiz_app/transaction_screen/presentation/model/get_history_response.dart';
import 'package:autobiz_app/transaction_screen/presentation/model/recent_history_request.dart';
import 'package:autobiz_app/transaction_screen/presentation/model/recent_history_response.dart';
import 'package:autobiz_app/website_screen/buy_mtn_share_count/presentation/model/buy_mtn_share_count_request.dart';
import 'package:autobiz_app/website_screen/buy_mtn_share_count/presentation/model/buy_mtn_share_count_response.dart';
import 'package:autobiz_app/website_screen/deploy_backend/presentation/model/deploy_backened_request.dart';
import 'package:autobiz_app/website_screen/deploy_backend/presentation/model/deploy_backened_response.dart';
import 'package:autobiz_app/website_screen/deploy_frontend/presentation/model/deploy_frontend_request.dart';
import 'package:autobiz_app/website_screen/deploy_frontend/presentation/model/deploy_frontend_response.dart';
import 'package:autobiz_app/website_screen/get_current_unit/presentation/model/get_current_limit_request.dart';
import 'package:autobiz_app/website_screen/get_current_unit/presentation/model/get_current_limit_response.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/model/get_hosting_request.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/model/get_hosting_response.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/model/purchase_hosting_request.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/model/purchase_hosting_response.dart';
import 'package:autobiz_app/website_screen/presentation/model/get_connected_website_request.dart';
import 'package:autobiz_app/website_screen/presentation/model/get_connected_website_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'rest_client.g.dart';

@RestApi()
abstract class RestClient {
  factory RestClient(Dio dio, {String baseUrl}) = _RestClient;

  @POST('autobizapp_mobile.php')
  Future<LoginScreenResponse> loginScreenRequest(
    @Body() LoginScreenRequest request,
  );

  @POST('autobizapp_mobile.php')
  Future<GetCurrentUnitResponse> getCurrentLimitRequest(
    @Body() GetCurrentUnitRequest request,
  );

  @POST('autobizapp_mobile.php')
  Future<DeployFrontendResponse> deployFrontendRequest(
    @Body() DeployFrontendRequest request,
  );

  @POST('autobizapp_mobile.php')
  Future<DeployBackendResponse> deployBackendRequest(
    @Body() DeployBackendRequest request,
  );

  @POST('autobizapp_mobile.php')
  Future<BuyMtnShareCountResponse> buyMtnShareCountRequest(
    @Body() BuyMtnShareCountRequest request,
  );

  @POST('autobizapp_mobile.php')
  Future<GetHistoryResponse> getHistoryRequest(
    @Body() GetHistoryRequest request,
  );

  @POST('autobizapp_mobile.php')
  Future<RecentHistoryResponse> recentHistoryRequest(
    @Body() RecentHistoryRequest request,
  );

  @POST('autobizapp_mobile.php')
  Future<RefreshDataResponse> refreshDataRequest(
    @Body() RefreshDataRequest request,
  );

  @POST('autobizapp_mobile.php')
  Future<ResetPasswordResponse> resetPasswordRequest(
    @Body() ResetPasswordRequest request,
  );

  @POST('autobizapp_mobile.php')
  Future<ForgotPasswordResponse> forgotPasswordRequest(
    @Body() ForgotPasswordRequest request,
  );

  @POST('autobizapp_mobile.php')
  Future<VerifyEmailResponse> verifyEmailRequest(
    @Body() VerifyEmailRequest request,
  );

  @POST('autobizapp_mobile.php')
  Future<RegistrationScreenResponse> registrationScreenRequest(
    @Body() RegistrationScreenRequest request,
  );

  @POST('autobizapp_mobile.php')
  Future<WebsiteDataResponse> websiteDataRequest(
    @Body() WebsiteDataRequest request,
  );
  @POST('autobizapp_mobile.php')
  Future<ResendotpResponse> resendotpRequest(@Body() ResendotpRequest request);
  @POST('autobizapp_mobile.php')
  Future<CompletekycResponse> completekycRequest(
    @Body() CompletekycRequest request,
  );
  @POST('autobizapp_mobile.php')
  Future<GenerateAccountNumberResponse> generateAccountNumberRequest(
    @Body() GenerateAccountNumberRequest request,
  );

  // Special handling for getConnectedWebsiteRequest to accept 400 responses
  @POST('autobizapp_mobile.php')
  @DioResponseType(ResponseType.json)
  Future<GetConnectedWebsiteResponse> getConnectedWebsiteRequest(
    @Body() GetConnectedWebsiteRequest request,
  );
  @POST('autobizapp_mobile.php')
  @DioResponseType(ResponseType.json)
  Future<GetHostingResponse> getHostingRequest(
    @Body() GetHostingRequest request,
  );

  @POST('autobizapp_mobile.php')
  @DioResponseType(ResponseType.json)
  Future<PurchaseHostingResponse> purchaseHostingRequest(
    @Body() PurchaseHostingRequest request,
  );
}

ProviderFamily<Dio, BaseEnv> _dio = Provider.family<Dio, BaseEnv>((ref, env) {
  final dio = Dio();
  dio.options.baseUrl = env.baseUrl;
  dio.options.headers = {'Content-Type': 'application/json'};

  // Configure validateStatus to accept both success and 400 responses
  dio.options.validateStatus = (status) {
    return status != null && ((status >= 200 && status < 300) || status == 400);
  };

  dio.interceptors.add(
    HeaderInterCeptor(dio: dio, secureStorage: ref.read(localStorageProvider)),
  );

  // Add logging interceptor for debugging
  dio.interceptors.add(
    LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (object) => print('🌐 API: $object'),
    ),
  );

  return dio;
});

final restClientProvider = Provider((ref) {
  final env = switch (F.appFlavor) {
    Flavor.prod => ProdEnv(),
    // Flavor.staging => StagingEnv(),
    // Flavor.dev => DevEnv(),
  };
  return RestClient(ref.read(_dio.call(env)));
});
