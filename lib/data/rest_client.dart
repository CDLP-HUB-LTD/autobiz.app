import 'package:autobiz_app/complete_kyc/presentation/model/complete_kyc_request.dart';
import 'package:autobiz_app/complete_kyc/presentation/model/complete_kyc_response.dart';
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
import 'package:autobiz_app/tickets/presentation/add_ticket_comment/add_ticket_comment_request.dart';
import 'package:autobiz_app/tickets/presentation/add_ticket_comment/add_ticket_comment_response.dart';
import 'package:autobiz_app/tickets/presentation/create_ticket/create_ticket_request.dart';
import 'package:autobiz_app/tickets/presentation/create_ticket/create_ticket_response.dart';
import 'package:autobiz_app/tickets/presentation/get_ticket/get_ticket_request.dart';
import 'package:autobiz_app/tickets/presentation/get_ticket/get_ticket_response.dart';
import 'package:autobiz_app/tickets/presentation/list_ticket/list_ticket_request.dart';
import 'package:autobiz_app/tickets/presentation/list_ticket/list_ticket_response.dart';
import 'package:autobiz_app/tickets/presentation/validate_ticket/validate_ticket_request.dart';
import 'package:autobiz_app/tickets/presentation/validate_ticket/validate_ticket_response.dart';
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
import 'package:autobiz_app/data/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Typed API methods used by the feature repositories.
class RestClient {
  RestClient(this._dio);

  final Dio _dio;

  Future<T> _post<T>(
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) decode, {
    String? bearerToken,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      autobizMobileEndpoint,
      data: body,
      options: Options(
        responseType: ResponseType.json,
        headers: bearerToken == null
            ? null
            : {'Authorization': 'Bearer $bearerToken'},
      ),
    );
    return decode(response.data!);
  }

  Future<LoginScreenResponse> loginScreenRequest(LoginScreenRequest request) =>
      _post(request.toJson(), LoginScreenResponse.fromJson);

  Future<GetCurrentUnitResponse> getCurrentLimitRequest(
    GetCurrentUnitRequest request,
  ) => _post(request.toJson(), GetCurrentUnitResponse.fromJson);

  Future<DeployFrontendResponse> deployFrontendRequest(
    DeployFrontendRequest request,
  ) => _post(request.toJson(), DeployFrontendResponse.fromJson);

  Future<DeployBackendResponse> deployBackendRequest(
    DeployBackendRequest request,
  ) => _post(request.toJson(), DeployBackendResponse.fromJson);

  Future<BuyMtnShareCountResponse> buyMtnShareCountRequest(
    BuyMtnShareCountRequest request,
  ) => _post(request.toJson(), BuyMtnShareCountResponse.fromJson);

  Future<GetHistoryResponse> getHistoryRequest(GetHistoryRequest request) =>
      _post(request.toJson(), GetHistoryResponse.fromJson);

  Future<RecentHistoryResponse> recentHistoryRequest(
    RecentHistoryRequest request,
  ) => _post(request.toJson(), RecentHistoryResponse.fromJson);

  Future<RefreshDataResponse> refreshDataRequest(
    RefreshDataRequest request, {
    String? bearerToken,
  }) => _post(
    request.toJson(),
    RefreshDataResponse.fromJson,
    bearerToken: bearerToken,
  );

  Future<ResetPasswordResponse> resetPasswordRequest(
    ResetPasswordRequest request,
  ) => _post(request.toJson(), ResetPasswordResponse.fromJson);

  Future<ForgotPasswordResponse> forgotPasswordRequest(
    ForgotPasswordRequest request,
  ) => _post(request.toJson(), ForgotPasswordResponse.fromJson);

  Future<VerifyEmailResponse> verifyEmailRequest(VerifyEmailRequest request) =>
      _post(request.toJson(), VerifyEmailResponse.fromJson);

  Future<RegistrationScreenResponse> registrationScreenRequest(
    RegistrationScreenRequest request,
  ) => _post(request.toJson(), RegistrationScreenResponse.fromJson);

  Future<WebsiteDataResponse> websiteDataRequest(WebsiteDataRequest request) =>
      _post(request.toJson(), WebsiteDataResponse.fromJson);

  Future<CreateTicketResponse> createTicketRequest(
    CreateTicketRequest request,
  ) => _post(request.toJson(), CreateTicketResponse.fromJson);

  Future<GetTicketDetailsResponse> getTicketDetailsRequest(
    GetTicketDetailsRequest request,
  ) => _post(request.toJson(), GetTicketDetailsResponse.fromJson);

  Future<bool> deletePendingTicket(int id) => _post({
    'process': 'au_mobile_ticket',
    'cmd': 'delete_ticket',
    'ticket_id': id,
  }, (json) => json['status'] == true);

  Future<ListTicketsResponse> listTicketsRequest(ListTicketsRequest request) =>
      _post(request.toJson(), ListTicketsResponse.fromJson);

  Future<ValidateTicketResponse> validateTicketRequest(
    ValidateTicketRequest request,
  ) => _post(request.toJson(), ValidateTicketResponse.fromJson);

  Future<AddTicketCommentResponse> addTicketCommentRequest(
    AddTicketCommentRequest request,
  ) => _post(request.toJson(), AddTicketCommentResponse.fromJson);

  Future<ResendotpResponse> resendotpRequest(ResendotpRequest request) =>
      _post(request.toJson(), ResendotpResponse.fromJson);

  Future<CompletekycResponse> completekycRequest(CompletekycRequest request) =>
      _post(request.toJson(), CompletekycResponse.fromJson);

  Future<GenerateAccountNumberResponse> generateAccountNumberRequest(
    GenerateAccountNumberRequest request,
  ) => _post(request.toJson(), GenerateAccountNumberResponse.fromJson);

  Future<GetConnectedWebsiteResponse> getConnectedWebsiteRequest(
    GetConnectedWebsiteRequest request,
  ) => _post(request.toJson(), GetConnectedWebsiteResponse.fromJson);

  Future<GetHostingResponse> getHostingRequest(GetHostingRequest request) =>
      _post(request.toJson(), GetHostingResponse.fromJson);

  Future<PurchaseHostingResponse> purchaseHostingRequest(
    PurchaseHostingRequest request,
  ) => _post(request.toJson(), PurchaseHostingResponse.fromJson);
}

final restClientProvider = Provider<RestClient>(
  (ref) => RestClient(ref.watch(apiDioProvider)),
);
