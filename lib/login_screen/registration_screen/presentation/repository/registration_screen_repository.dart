import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/login_screen/registration_screen/presentation/model/registration_screen_request.dart';
import 'package:autobiz_app/login_screen/registration_screen/presentation/model/registration_screen_response.dart';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class RegistrationScreenRepository {
  RegistrationScreenRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<RegistrationScreenResponse>> registrationScreen(
    RegistrationScreenRequest registrationScreenRequest,
  ) async {
    try {
      final response = await _restClient.registrationScreenRequest(
        registrationScreenRequest,
      );

      return BaseResponse<RegistrationScreenResponse>(
        status: response.status!,
        data: response,
      );
    } on DioException catch (e) {
      return AppException.handleError(e);
    }
  }
}

final registrationScreenRepositoryProvider =
    Provider<RegistrationScreenRepository>(
      (ref) => RegistrationScreenRepository(ref.read(restClientProvider)),
    );
