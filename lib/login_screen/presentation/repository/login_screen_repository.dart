import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_request.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class LoginScreenRepository {
  LoginScreenRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<LoginScreenResponse>> loginScreen(
    LoginScreenRequest loginScreenRequest,
  ) async {
    try {
      final response = await _restClient.loginScreenRequest(loginScreenRequest);

      return BaseResponse<LoginScreenResponse>(
        status: response.status!,
        data: response,
      );
    } on DioException catch (e) {
      return AppException.handleError(e);
    }
  }
}

final loginScreenRepositoryProvider = Provider<LoginScreenRepository>(
  (ref) => LoginScreenRepository(ref.read(restClientProvider)),
);
