import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/website_screen/buy_mtn_share_count/presentation/model/buy_mtn_share_count_request.dart';
import 'package:autobiz_app/website_screen/buy_mtn_share_count/presentation/model/buy_mtn_share_count_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class BuyMtnShareCountRepository {
  BuyMtnShareCountRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<BuyMtnShareCountResponse>> buyMtnShareCount(
    BuyMtnShareCountRequest buyMtnShareCountRequest,
  ) async {
    try {
      final response = await _restClient.buyMtnShareCountRequest(
        buyMtnShareCountRequest,
      );

      return BaseResponse<BuyMtnShareCountResponse>(
        status: response.status ?? false,

        data: response,
      );
    } on DioException catch (e) {
      return AppException.handleError(e);
    }
  }
}

final buyMtnShareCountRepositoryProvider = Provider<BuyMtnShareCountRepository>(
  (ref) => BuyMtnShareCountRepository(ref.read(restClientProvider)),
);
