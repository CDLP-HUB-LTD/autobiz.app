import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/login_screen/forgot_password/presentation/model/forgot_password_request.dart';
import 'package:autobiz_app/login_screen/forgot_password/presentation/model/forgot_password_response.dart';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class ForgotPasswordRepository {
  ForgotPasswordRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<ForgotPasswordResponse>> forgotPassword(
    ForgotPasswordRequest forgotPasswordRequest,
  ) async {
    try {
      final response = await _restClient.forgotPasswordRequest(
        forgotPasswordRequest,
      );

      return BaseResponse<ForgotPasswordResponse>(
        status: response.status!,
        data: response,
      );
    } on DioException catch (e) {
      return AppException.handleError(e);
    }
  }
}

final forgotPasswordRepositoryProvider = Provider<ForgotPasswordRepository>(
  (ref) => ForgotPasswordRepository(ref.read(restClientProvider)),
);
