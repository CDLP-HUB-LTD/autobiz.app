import 'package:autobiz_app/generate_account/presentation/model/generate_account_number_request.dart';
import 'package:autobiz_app/generate_account/presentation/notifier/generate_account_number_state.dart';
import 'package:autobiz_app/generate_account/presentation/repository/generate_account_number_repository.dart';
import 'package:autobiz_app/utils/enums.dart';
import '../model/generate_account_number_response.dart';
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

  Future<GenerateAccountNumberResponse> submit(
    GenerateAccountNumberRequest request,
  ) async {
    state = state.copyWith(generateAccountNumberState: LoadState.loading);
    try {
      final result = await _generateAccountNumberRepository
          .generateAccountNumber(request);
      final response =
          result.data ??
          GenerateAccountNumberResponse(serverMessage: result.serverMessage);
      state = state.copyWith(
        generateAccountNumberState:
            response.status &&
                !response.otpRequired &&
                response.accounts.isNotEmpty
            ? LoadState.success
            : LoadState.idle,
        generateAccountNumberResponse: response,
      );
      return response;
    } catch (_) {
      state = state.copyWith(generateAccountNumberState: LoadState.idle);
      return const GenerateAccountNumberResponse(
        serverMessage: 'Could not confirm the account. Please try again.',
      );
    }
  }
}

final generateAccountNumberNotifierProvider =
    NotifierProvider.autoDispose<
      GenerateAccountNumberNotifier,
      GenerateAccountNumberState
    >(GenerateAccountNumberNotifier.new);
