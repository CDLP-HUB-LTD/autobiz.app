import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/transaction_screen/presentation/model/get_history_request.dart';
import 'package:autobiz_app/transaction_screen/presentation/model/get_history_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class GetHistoryRepository {
  GetHistoryRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<GetHistoryResponse>> getHistory(
    GetHistoryRequest getHistoryRequest,
  ) async {
    try {
      final response = await _restClient.getHistoryRequest(getHistoryRequest);

      return BaseResponse<GetHistoryResponse>(
        status: response.status!,
        data: response,
      );
    } on DioException catch (e) {
      return AppException.handleError(e);
    }
  }
}

final getHistoryRepositoryProvider = Provider<GetHistoryRepository>(
  (ref) => GetHistoryRepository(ref.read(restClientProvider)),
);
