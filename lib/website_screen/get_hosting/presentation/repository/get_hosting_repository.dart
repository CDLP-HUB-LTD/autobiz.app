import 'dart:developer';
import 'package:autobiz_app/core/config/base_response/base_response.dart';
import 'package:autobiz_app/core/config/exception/app_exception.dart';
import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/model/get_hosting_request.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/model/get_hosting_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GetHostingRepository {
  GetHostingRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<GetHostingResponse>> getHosting(
    GetHostingRequest request,
  ) async {
    try {
      log('=== REPOSITORY: Starting getHosting ===');
      log('Request data: ${request.toJson()}');

      final response = await _restClient.getHostingRequest(request);

      // This shouldn't execute due to HTTP 400, but if it does:
      log('✅ REPOSITORY: Got 200 response');
      // log('Response status: ${response.status}');
      log('Response server message: ${response.serverMessage}');

      return BaseResponse<GetHostingResponse>(
        status: true, // Always return true for successful parsing
        data: response,
        serverMessage: response.serverMessage,
      );
    } on DioException catch (e) {
      log('❌ REPOSITORY: DioException caught');
      log('Error type: ${e.type}');
      log('Response status code: ${e.response?.statusCode}');

      // Handle HTTP 400 responses (which your API seems to return)
      if (e.response?.statusCode == 400 && e.response?.data != null) {
        log('🔄 REPOSITORY: Parsing 400 response as valid data');

        try {
          final responseData = e.response!.data as Map<String, dynamic>;
          log('Raw response data: $responseData');

          final parsedResponse = GetHostingResponse.fromJson(responseData);

          log('✅ REPOSITORY: Successfully parsed response');
          //  log('- Parsed status: ${parsedResponse.status}');
          log('- Server message: ${parsedResponse.serverMessage}');
          log('- DataResult count: ${parsedResponse.dataResult?.length ?? 0}');

          // Show detailed hosting data if found
          if (parsedResponse.dataResult != null &&
              parsedResponse.dataResult!.isNotEmpty) {
            log(
              '🎉 REPOSITORY: Found ${parsedResponse.dataResult!.length} hosting records!',
            );
            for (int i = 0; i < parsedResponse.dataResult!.length; i++) {
              final hosting = parsedResponse.dataResult![i];
              log('  Hosting $i: ${hosting.toString()}');
            }
          } else {
            log('😞 REPOSITORY: No hosting data in dataResult field');
          }

          // CRITICAL: Always return success so UI gets the data
          return BaseResponse<GetHostingResponse>(
            status: true, // Force success so UI shows data
            data: parsedResponse,
            serverMessage: parsedResponse.serverMessage,
          );
        } catch (parseError) {
          log('❌ REPOSITORY: Parse error: $parseError');
          return AppException.handleError(e);
        }
      }

      // For other HTTP status codes
      log('❌ REPOSITORY: Unhandled HTTP status: ${e.response?.statusCode}');
      return AppException.handleError(e);
    } catch (e) {
      log('❌ REPOSITORY: Unexpected error: $e');
      rethrow;
    }
  }
}

final getHostingRepositoryProvider = Provider<GetHostingRepository>(
  (ref) => GetHostingRepository(ref.read(restClientProvider)),
);
