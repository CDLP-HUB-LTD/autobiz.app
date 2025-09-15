import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/generate_account/presentation/model/generate_account_number_request.dart';
import 'package:autobiz_app/generate_account/presentation/model/generate_account_number_response.dart';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class GenerateAccountNumberRepository {
  GenerateAccountNumberRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<GenerateAccountNumberResponse>> generateAccountNumber(
    GenerateAccountNumberRequest generateAccountNumberRequest,
  ) async {
    try {
      final response = await _restClient.generateAccountNumberRequest(
        generateAccountNumberRequest,
      );

      return BaseResponse<GenerateAccountNumberResponse>(
        status: response.status!,
        data: response,
      );
    } on DioException catch (e) {
      return AppException.handleError(e);
    }
  }
}

final generateAccountNumberRepositoryProvider =
    Provider<GenerateAccountNumberRepository>(
      (ref) => GenerateAccountNumberRepository(ref.read(restClientProvider)),
    );
