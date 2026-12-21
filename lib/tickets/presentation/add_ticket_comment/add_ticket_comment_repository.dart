import 'package:autobiz_app/core/config/base_response/base_response.dart';

import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/tickets/presentation/add_ticket_comment/add_ticket_comment_request.dart';
import 'package:autobiz_app/tickets/presentation/add_ticket_comment/add_ticket_comment_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:autobiz_app/core/config/exception/app_exception.dart';

class AddTicketCommentRepository {
  AddTicketCommentRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<AddTicketCommentResponse>> addTicketComment(
    AddTicketCommentRequest addTicketCommentRequest,
  ) async {
    try {
      final response = await _restClient.addTicketCommentRequest(
        addTicketCommentRequest,
      );

      return BaseResponse<AddTicketCommentResponse>(
        status: response.status ?? false,
        data: response,
      );
    } on DioException catch (e) {
      return AppException.handleError(e);
    }
  }
}

final addTicketCommentRepositoryProvider = Provider<AddTicketCommentRepository>(
  (ref) => AddTicketCommentRepository(ref.read(restClientProvider)),
);
