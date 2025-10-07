// ignore_for_file: avoid_print

import 'package:autobiz_app/complete_kyc/presentation/model/complete_kyc_request.dart';
import 'package:autobiz_app/complete_kyc/presentation/notifier/complete_kyc_state.dart';
import 'package:autobiz_app/complete_kyc/presentation/repository/complete_kyc_repository.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CompletekycNotifier extends AutoDisposeNotifier<CompletekycState> {
  CompletekycNotifier();

  late final CompletekycRepository _completekycRepository;

  @override
  CompletekycState build() {
    _completekycRepository = ref.read(completekycRepositoryProvider);
    return CompletekycState.initial();
  }

  Future<void> completekyc({
    required void Function(String message) onSuccess,
    required CompletekycRequest data,
    required void Function(String error) onError,
  }) async {
    state = state.copyWith(completekycState: LoadState.loading);

    try {
      final value = await _completekycRepository.completekyc(data);

      print('💡💡[LOG]💡💡 Repository returned: ${value.toString()}');

      // Get the server message - try multiple sources
      String serverMessage = '';
      if (value.serverMessage != null && value.serverMessage!.isNotEmpty) {
        serverMessage = value.serverMessage!;
      } else if (value.data?.data?.trueResponse != null &&
          value.data!.data!.trueResponse!.isNotEmpty) {
        serverMessage = value.data!.data!.trueResponse!;
      }

      print('💡💡[LOG]💡💡 Final server message: "$serverMessage"');

      // Check for known failure messages
      bool isFailure =
          serverMessage.toLowerCase().contains(
            'did not meet verification criteria',
          ) ||
          serverMessage.toLowerCase().contains('verification done already') ||
          serverMessage.toLowerCase().contains('invalid') ||
          serverMessage.toLowerCase().contains('failed') ||
          serverMessage.toLowerCase().contains('error');

      if (value.status == true && !isFailure) {
        // Real success
        print('💡💡[LOG]💡💡 Treating as SUCCESS');
        state = state.copyWith(
          completekycState: LoadState.success,
          completekycResponse: value.data,
        );
        onSuccess(
          serverMessage.isNotEmpty ? serverMessage : 'Verification successful',
        );
      } else {
        // Failure
        print('💡💡[LOG]💡💡 Treating as FAILURE');
        print('💡💡[LOG]💡💡 Will call onError with: "$serverMessage"');

        state = state.copyWith(completekycState: LoadState.idle);

        // Force the callback to work by using a future
        Future.microtask(() {
          print('💡💡[LOG]💡💡 Executing onError callback...');
          onError(
            serverMessage.isNotEmpty ? serverMessage : 'Verification failed',
          );
          print('💡💡[LOG]💡💡 onError callback completed');
        });
      }
    } catch (e) {
      print('💡💡[LOG]💡💡 Exception caught: $e');
      state = state.copyWith(completekycState: LoadState.idle);
      Future.microtask(() => onError(e.toString()));
    }
  }
}

final completekycNotifierProvider =
    NotifierProvider.autoDispose<CompletekycNotifier, CompletekycState>(
      CompletekycNotifier.new,
    );
