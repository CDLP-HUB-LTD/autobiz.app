import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/login_screen/registration_screen/presentation/model/website_data_request.dart';
import 'package:autobiz_app/login_screen/registration_screen/presentation/model/website_data_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class WebsiteDataRepository {
  WebsiteDataRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<WebsiteDataResponse>> websiteData(
    WebsiteDataRequest websiteDataRequest,
  ) async {
    try {
      final response = await _restClient.websiteDataRequest(websiteDataRequest);

      return BaseResponse<WebsiteDataResponse>(
        status: response.status!,
        data: response,
      );
    } on DioException catch (e) {
      return AppException.handleError(e);
    }
  }
}

final websiteDataRepositoryProvider = Provider<WebsiteDataRepository>(
  (ref) => WebsiteDataRepository(ref.read(restClientProvider)),
);
