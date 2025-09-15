import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/login_screen/reset_password/presentation/model/reset_password_request.dart';
import 'package:autobiz_app/login_screen/reset_password/presentation/model/reset_password_response.dart';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class ResetPasswordRepository {
  ResetPasswordRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<ResetPasswordResponse>> resetPassword(
    ResetPasswordRequest resetPasswordRequest,
  ) async {
    try {
      final response = await _restClient.resetPasswordRequest(
        resetPasswordRequest,
      );

      return BaseResponse<ResetPasswordResponse>(
        status: response.status!,
        data: response,
      );
    } on DioException catch (e) {
      return AppException.handleError(e);
    }
  }
}

final resetPasswordRepositoryProvider = Provider<ResetPasswordRepository>(
  (ref) => ResetPasswordRepository(ref.read(restClientProvider)),
);
