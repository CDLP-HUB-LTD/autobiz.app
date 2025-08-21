import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';

import 'package:autobiz_app/website_screen/get_hosting/presentation/model/purchase_hosting_request.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/model/purchase_hosting_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class PurchaseHostingRepository {
  PurchaseHostingRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<PurchaseHostingResponse>> purchaseHosting(
    PurchaseHostingRequest purchaseHostingRequest,
  ) async {
    try {
      final response = await _restClient.purchaseHostingRequest(
        purchaseHostingRequest,
      );

      return BaseResponse<PurchaseHostingResponse>(
        status: response.status!,
        data: response,
      );
    } on DioException catch (e) {
      return AppException.handleError(e);
    }
  }
}

final purchaseHostingRepositoryProvider = Provider<PurchaseHostingRepository>(
  (ref) => PurchaseHostingRepository(ref.read(restClientProvider)),
);
