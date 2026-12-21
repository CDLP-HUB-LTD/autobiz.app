import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/website_screen/get_current_unit/presentation/model/get_current_limit_request.dart';
import 'package:autobiz_app/website_screen/get_current_unit/presentation/model/get_current_limit_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class GetCurrentUnitRepository {
  GetCurrentUnitRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<GetCurrentUnitResponse>> getCurrentUnit(
    GetCurrentUnitRequest getCurrentLimitRequest,
  ) async {
    try {
      final response = await _restClient.getCurrentLimitRequest(
        getCurrentLimitRequest,
      );

      return BaseResponse<GetCurrentUnitResponse>(
        status: response.status!,
        data: response,
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic> && data['server_message'] != null) {
        return BaseResponse(
          status: false,
          serverMessage: data['server_message'].toString(),
        );
      }
      return AppException.handleError(e);
    }
  }
}

final getCurrentUnitRepositoryProvider = Provider<GetCurrentUnitRepository>(
  (ref) => GetCurrentUnitRepository(ref.read(restClientProvider)),
);
