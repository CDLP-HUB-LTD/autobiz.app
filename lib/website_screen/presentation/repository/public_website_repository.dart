import 'package:autobiz_app/data/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/public_website_request.dart';
import '../model/public_website_response.dart';

final publicWebsiteRepositoryProvider = Provider<PublicWebsiteRepository>(
  (ref) => PublicWebsiteRepository(ref.watch(apiDioProvider)),
);

class PublicWebsiteRepository {
  PublicWebsiteRepository(this._dio);

  final Dio _dio;

  Future<Object?> fetch(
    PublicWebsiteRequest request, {
    CancelToken? cancelToken,
  }) async {
    final Response<Object?> response;
    try {
      response = await _dio.post<Object?>(
        autobizMobileEndpoint,
        data: request.toJson(),
        options: Options(
          responseType: ResponseType.plain,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 25),
        ),
        cancelToken: cancelToken,
      );
    } on DioException catch (error) {
      final responseBody = error.response?.data;
      if (responseBody != null) {
        final failure = decodePublicWebsiteResponse(responseBody);
        throw PublicWebsiteApiException(
          failure.serverMessage ?? 'AutoBiz could not complete the request.',
        );
      }
      throw const PublicWebsiteApiException(
        'Could not reach AutoBiz. Check your connection and try again.',
      );
    }

    final result = decodePublicWebsiteResponse(response.data);
    if (result.status ||
        _isEmptyResult(request.command, result.serverMessage)) {
      return result.data;
    }
    throw PublicWebsiteApiException(
      result.serverMessage ?? 'AutoBiz could not complete the request.',
    );
  }

  bool _isEmptyResult(PublicWebsiteCommand command, String? message) {
    return switch (command) {
      PublicWebsiteCommand.faqs => message?.toLowerCase() == 'no faqs found',
      PublicWebsiteCommand.discoverySources =>
        message?.toLowerCase() == 'no records found',
      _ => false,
    };
  }
}
