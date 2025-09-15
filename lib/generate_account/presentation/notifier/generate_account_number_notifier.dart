import 'package:autobiz_app/generate_account/presentation/model/generate_account_number_request.dart';
import 'package:autobiz_app/generate_account/presentation/notifier/generate_account_number_state.dart';
import 'package:autobiz_app/generate_account/presentation/repository/generate_account_number_repository.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GenerateAccountNumberNotifier
    extends AutoDisposeNotifier<GenerateAccountNumberState> {
  GenerateAccountNumberNotifier();

  late final GenerateAccountNumberRepository _generateAccountNumberRepository;

  @override
  GenerateAccountNumberState build() {
    _generateAccountNumberRepository = ref.read(
      generateAccountNumberRepositoryProvider,
    );
    return GenerateAccountNumberState.initial();
  }

  Future<void> generateAccountNumber({
    required void Function(String message) onSuccess,
    required GenerateAccountNumberRequest data,
    required void Function(String error) onError,
  }) async {
    state = state.copyWith(generateAccountNumberState: LoadState.loading);

    try {
      final value = await _generateAccountNumberRepository
          .generateAccountNumber(data);
      if (!value.status) {
        throw Exception(value.data?.serverMessage ?? ' failed');
      }
      state = state.copyWith(
        generateAccountNumberState: LoadState.success,
        generateAccountNumberResponse: value.data,
      );

      onSuccess(value.data?.serverMessage ?? ' successful');
    } catch (e) {
      // Call error callback - UNCOMMENT THIS!
      onError(e.toString());

      state = state.copyWith(generateAccountNumberState: LoadState.idle);
    }
  }
}

final generateAccountNumberNotifierProvider =
    NotifierProvider.autoDispose<
      GenerateAccountNumberNotifier,
      GenerateAccountNumberState
    >(GenerateAccountNumberNotifier.new);
