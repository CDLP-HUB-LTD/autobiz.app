import 'dart:developer';
import 'package:autobiz_app/core/config/base_response/base_response.dart';
import 'package:autobiz_app/core/config/exception/app_exception.dart';
import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/website_screen/presentation/model/get_connected_website_request.dart';
import 'package:autobiz_app/website_screen/presentation/model/get_connected_website_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GetConnectedWebsiteRepository {
  GetConnectedWebsiteRepository(this._restClient);
  final RestClient _restClient;

  Future<BaseResponse<GetConnectedWebsiteResponse>> getConnectedWebsite(
    GetConnectedWebsiteRequest request,
  ) async {
    try {
      log('=== REPOSITORY: Starting getConnectedWebsite ===');
      log('Request data: ${request.toJson()}');

      final response = await _restClient.getConnectedWebsiteRequest(request);

      // This shouldn't execute due to HTTP 400, but if it does:
      log('✅ REPOSITORY: Got 200 response');
      log('Response status: ${response.status}');
      log('Response data count: ${response.data?.length ?? 0}');

      return BaseResponse<GetConnectedWebsiteResponse>(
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

          final parsedResponse = GetConnectedWebsiteResponse.fromJson(
            responseData,
          );

          log('✅ REPOSITORY: Successfully parsed response');
          log('- Parsed status: ${parsedResponse.status}');
          log('- Server message: ${parsedResponse.serverMessage}');
          log('- Data count: ${parsedResponse.data?.length ?? 0}');
          log('- DataResult count: ${parsedResponse.dataResult?.length ?? 0}');

          // Show detailed website data if found
          if (parsedResponse.data != null && parsedResponse.data!.isNotEmpty) {
            log(
              '🎉 REPOSITORY: Found ${parsedResponse.data!.length} websites!',
            );
            for (int i = 0; i < parsedResponse.data!.length; i++) {
              final website = parsedResponse.data![i];
              log(
                '  Website $i: ${website.domainName} (ID: ${website.id}, URL: ${website.domainUrl}, Status: ${website.status})',
              );
            }
          } else {
            log('😞 REPOSITORY: No websites in data field');
          }

          // CRITICAL: Always return success so UI gets the data
          return BaseResponse<GetConnectedWebsiteResponse>(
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

final getConnectedWebsiteRepositoryProvider =
    Provider<GetConnectedWebsiteRepository>(
      (ref) => GetConnectedWebsiteRepository(ref.read(restClientProvider)),
    );
