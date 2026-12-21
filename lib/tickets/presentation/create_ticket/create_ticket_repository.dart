import 'dart:developer';
import 'package:autobiz_app/core/config/base_response/base_response.dart';
import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/tickets/presentation/create_ticket/create_ticket_request.dart';
import 'package:autobiz_app/tickets/presentation/create_ticket/create_ticket_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:autobiz_app/core/config/exception/app_exception.dart';

class CreateTicketRepository {
  CreateTicketRepository(this._restClient);

  final RestClient _restClient;

  Future<BaseResponse<Data>> createTicket(
    CreateTicketRequest createTicketRequest,
  ) async {
    try {
      log('📝 Creating ticket: ${createTicketRequest.toJson()}');

      final response = await _restClient.createTicketRequest(
        createTicketRequest,
      );

      log('✅ REPOSITORY: Ticket API response received');
      log('Server Status: ${response.status}');
      log('Server Message: ${response.serverMessage}');
      log('Ticket ID: ${response.data?.ticketId}');

      // Return BaseResponse<Data> with the nested data
      return BaseResponse<Data>(
        status: response.status ?? false,
        data: response.data, // This is of type Data
        serverMessage: response.serverMessage,
      );
    } on DioException catch (e) {
      log('❌ REPOSITORY: DioException caught');
      log('Error type: ${e.type}');
      log('Response status code: ${e.response?.statusCode}');

      // Use AppException to handle the error
      return AppException.handleError<Data>(
        e,
        fromJsonT: (json) {
          final response = CreateTicketResponse.fromJson(json);
          return response.data!;
        },
      );
    } catch (e) {
      log('❌ REPOSITORY: Unexpected error: $e');
      rethrow;
    }
  }
}

final createTicketRepositoryProvider = Provider<CreateTicketRepository>(
  (ref) => CreateTicketRepository(ref.read(restClientProvider)),
);
