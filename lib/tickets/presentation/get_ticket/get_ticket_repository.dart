import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/tickets/presentation/get_ticket/get_ticket_request.dart';
import 'package:autobiz_app/tickets/presentation/get_ticket/get_ticket_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class GetTicketDetailsRepository {
  GetTicketDetailsRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<GetTicketDetailsResponse>> getTicketDetails(
    GetTicketDetailsRequest createTicketRequest,
  ) async {
    try {
      final response = await _restClient.getTicketDetailsRequest(
        createTicketRequest,
      );

      return BaseResponse<GetTicketDetailsResponse>(
        status: response.status!,
        data: response,
      );
    } on DioException catch (e) {
      return AppException.handleError(e);
    }
  }
}

final getTicketDetailsRepositoryProvider = Provider<GetTicketDetailsRepository>(
  (ref) => GetTicketDetailsRepository(ref.read(restClientProvider)),
);
