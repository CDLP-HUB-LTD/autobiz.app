import 'package:autobiz_app/complete_kyc/presentation/model/complete_kyc_request.dart';
import 'package:autobiz_app/complete_kyc/presentation/model/complete_kyc_response.dart';
import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class CompletekycRepository {
  CompletekycRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<CompletekycResponse>> completekyc(
    CompletekycRequest completekycRequest,
  ) async {
    try {
      final response = await _restClient.completekycRequest(completekycRequest);

      return BaseResponse<CompletekycResponse>(
        status: response.status!,
        data: response,
      );
    } on DioException catch (e) {
      return AppException.handleError(e);
    }
  }
}

final completekycRepositoryProvider = Provider<CompletekycRepository>(
  (ref) => CompletekycRepository(ref.read(restClientProvider)),
);
