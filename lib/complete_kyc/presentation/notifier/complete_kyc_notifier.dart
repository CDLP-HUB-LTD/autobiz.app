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

      final message =
          value.data?.serverMessage ??
          value.serverMessage ??
          value.data?.data?.trueResponse;
      if (value.status) {
        state = state.copyWith(
          completekycState: LoadState.success,
          completekycResponse: value.data,
        );
        onSuccess(message ?? 'Verification successful');
      } else {
        state = state.copyWith(completekycState: LoadState.idle);
        onError(message ?? 'Verification failed');
      }
    } catch (_) {
      state = state.copyWith(completekycState: LoadState.idle);
      onError('Could not confirm verification. Please try again.');
    }
  }
}

final completekycNotifierProvider =
    NotifierProvider.autoDispose<CompletekycNotifier, CompletekycState>(
      CompletekycNotifier.new,
    );
