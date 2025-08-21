import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/transaction_screen/presentation/model/recent_history_request.dart';
import 'package:autobiz_app/transaction_screen/presentation/model/recent_history_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class RecentHistoryRepository {
  RecentHistoryRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<RecentHistoryResponse>> recentHistory(
    RecentHistoryRequest recentHistoryRequest,
  ) async {
    try {
      final response = await _restClient.recentHistoryRequest(
        recentHistoryRequest,
      );

      return BaseResponse<RecentHistoryResponse>(
        status: response.status!,
        data: response,
      );
    } on DioException catch (e) {
      return AppException.handleError(e);
    }
  }
}

final recentHistoryRepositoryProvider = Provider<RecentHistoryRepository>(
  (ref) => RecentHistoryRepository(ref.read(restClientProvider)),
);
