import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/login_screen/otp_screen/presentation/model/resend_otp_request.dart';
import 'package:autobiz_app/login_screen/otp_screen/presentation/model/resend_otp_response.dart';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class ResendotpRepository {
  ResendotpRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<ResendotpResponse>> resendotp(
    ResendotpRequest resendotpRequest,
  ) async {
    try {
      final response = await _restClient.resendotpRequest(resendotpRequest);

      return BaseResponse<ResendotpResponse>(
        status: response.status!,
        data: response,
      );
    } on DioException catch (e) {
      return AppException.handleError(e);
    }
  }
}

final resendotpRepositoryProvider = Provider<ResendotpRepository>(
  (ref) => ResendotpRepository(ref.read(restClientProvider)),
);
