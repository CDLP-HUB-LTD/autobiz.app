import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/hosting_screen/presentation/model/refresh_data_request.dart';
import 'package:autobiz_app/hosting_screen/presentation/model/refresh_data_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class RefreshDataRepository {
  RefreshDataRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<RefreshDataResponse>> refreshData(
    RefreshDataRequest refreshDataRequest,
  ) async {
    try {
      final response = await _restClient.refreshDataRequest(refreshDataRequest);

      return BaseResponse<RefreshDataResponse>(
        status: response.status!,
        data: response,
      );
    } on DioException catch (e) {
      return AppException.handleError(e);
    }
  }
}

final refreshDataRepositoryProvider = Provider<RefreshDataRepository>(
  (ref) => RefreshDataRepository(ref.read(restClientProvider)),
);
