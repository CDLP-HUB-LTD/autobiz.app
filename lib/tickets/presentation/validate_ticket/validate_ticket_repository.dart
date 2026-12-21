import 'dart:developer';
import 'package:autobiz_app/core/config/base_response/base_response.dart';
import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/tickets/presentation/validate_ticket/validate_ticket_request.dart';
import 'package:autobiz_app/tickets/presentation/validate_ticket/validate_ticket_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:autobiz_app/core/config/exception/app_exception.dart';

class ValidateTicketRepository {
  ValidateTicketRepository(this._restClient);

  final RestClient _restClient;

  Future<BaseResponse<Data>> validateTicket(
    ValidateTicketRequest validateTicketRequest,
  ) async {
    try {
      log('📝 Validating ticket: ${validateTicketRequest.toJson()}');

      final response = await _restClient.validateTicketRequest(
        validateTicketRequest,
      );

      log('✅ REPOSITORY: Validate ticket API response received');

      // Return BaseResponse<Data> with the nested data
      return BaseResponse<Data>(
        status: response.serverStatus ?? false,
        data: response.data, // This is of type Data
        serverMessage: response.serverMessage,
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        return BaseResponse<Data>(
          status: false,
          serverMessage: data['server_message']?.toString(),
        );
      }
      return AppException.handleError<Data>(e);
    } catch (e) {
      log('❌ REPOSITORY: Unexpected error: $e');
      rethrow;
    }
  }
}

final validateTicketRepositoryProvider = Provider<ValidateTicketRepository>(
  (ref) => ValidateTicketRepository(ref.read(restClientProvider)),
);
