import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';

import 'package:autobiz_app/website_screen/deploy_frontend/presentation/model/deploy_frontend_request.dart';
import 'package:autobiz_app/website_screen/deploy_frontend/presentation/model/deploy_frontend_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class DeployFrontendRepository {
  DeployFrontendRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<DeployFrontendResponse>> deployFrontend(
    DeployFrontendRequest deployFrontendRequest,
  ) async {
    try {
      final response = await _restClient.deployFrontendRequest(
        deployFrontendRequest,
      );

      return BaseResponse<DeployFrontendResponse>(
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

final deployFrontendRepositoryProvider = Provider<DeployFrontendRepository>(
  (ref) => DeployFrontendRepository(ref.read(restClientProvider)),
);
