import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/login_screen/otp_screen/presentation/model/verify_email_request.dart';
import 'package:autobiz_app/login_screen/otp_screen/presentation/model/verify_email_response.dart';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class VerifyEmailRepository {
  VerifyEmailRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<VerifyEmailResponse>> verifyEmail(
    VerifyEmailRequest verifyEmailRequest,
  ) async {
    try {
      final response = await _restClient.verifyEmailRequest(verifyEmailRequest);

      return BaseResponse<VerifyEmailResponse>(
        status: response.status!,
        data: response,
      );
    } on DioException catch (e) {
      return AppException.handleError(e);
    }
  }
}

final verifyEmailRepositoryProvider = Provider<VerifyEmailRepository>(
  (ref) => VerifyEmailRepository(ref.read(restClientProvider)),
);
