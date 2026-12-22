import 'package:autobiz_app/data/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/arena_request.dart';
import '../model/arena_response.dart';

final arenaRepositoryProvider = Provider<ArenaRepository>(
  (ref) => ArenaRepository(ref.watch(apiDioProvider)),
);

class ArenaRepository {
  ArenaRepository(this._dio);

  final Dio _dio;

  Future<ArenaReply> call(ArenaRequest request) async {
    try {
      final response = await _dio.post<Object>(
        autobizMobileEndpoint,
        data: await request.toBody(),
        options: Options(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 25),
          sendTimeout: const Duration(seconds: 25),
        ),
      );
      final result = arenaMap(response.data);
      final data = arenaMap(result['data']);
      if (data['pending'] == true ||
          data['resolved'] == false ||
          (data['charged'] == true &&
              data['resolved'] != true &&
              result['status'] != true) ||
          arenaText(result['text_status']).toLowerCase() == 'pending') {
        throw ArenaException(
          _message(result),
          uncertain: true,
          reference: data['request_id']?.toString(),
        );
      }
      if ((result['status'] ?? result['server_status']) != true) {
        throw _failure(result);
      }
      return ArenaReply(arenaMap(result['data']), _message(result));
    } on DioException catch (error) {
      if (error.response?.data == null ||
          (error.response?.statusCode ?? 0) >= 500) {
        throw const ArenaException(
          'Could not confirm the result. Check your connection and try again.',
          uncertain: true,
        );
      }
      throw _failure(arenaMap(error.response?.data));
    }
  }

  static ArenaException _failure(ArenaData result) {
    if (result['error_code']?.toString() == '1946') {
      return const ArenaException('Sign in again to use Autobiz Arena.');
    }
    final message = _message(result);
    if (message.startsWith('Invalid Process:')) {
      return const ArenaException(
        'Autobiz Arena is currently unavailable on the mobile server.',
      );
    }
    return ArenaException(
      message,
      uncertain:
          result['error_code']?.toString() == '1951' ||
          (result['status'] ?? result['server_status']) != false,
      terminal:
          arenaMap(result['data'])['resolved'] == true ||
          message == 'No payment with that reference.',
    );
  }

  static String _message(Object? value) {
    final message = arenaMap(value)['server_message']?.toString().trim();
    return message == null || message.isEmpty
        ? 'Autobiz returned an unexpected response.'
        : message;
  }
}
