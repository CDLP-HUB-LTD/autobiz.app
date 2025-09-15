import 'package:autobiz_app/login_screen/otp_screen/presentation/model/verify_email_request.dart';
import 'package:autobiz_app/login_screen/otp_screen/presentation/notifier/verify_email_state.dart';
import 'package:autobiz_app/login_screen/otp_screen/presentation/repository/verify_email_repository.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VerifyEmailNotifier extends AutoDisposeNotifier<VerifyEmailState> {
  VerifyEmailNotifier();

  late final VerifyEmailRepository _verifyEmailRepository;

  @override
  VerifyEmailState build() {
    _verifyEmailRepository = ref.read(verifyEmailRepositoryProvider);
    return VerifyEmailState.initial();
  }

  Future<void> verifyEmail({
    required void Function(String message) onSuccess,
    required VerifyEmailRequest data,
    required void Function(String error) onError,
  }) async {
    state = state.copyWith(verifyEmailState: LoadState.loading);

    try {
      final value = await _verifyEmailRepository.verifyEmail(data);
      if (!value.status) {
        throw Exception(value.serverMessage ?? ' failed');
      }
      state = state.copyWith(
        verifyEmailState: LoadState.success,
        verifyEmailResponse: value.data,
      );

      onSuccess(value.serverMessage ?? ' Email verified successfully');
    } catch (e) {
      // Call error callback - UNCOMMENT THIS!
      onError(e.toString());

      state = state.copyWith(verifyEmailState: LoadState.idle);
    }
  }
}

final verifyEmailNotifierProvider =
    NotifierProvider.autoDispose<VerifyEmailNotifier, VerifyEmailState>(
      VerifyEmailNotifier.new,
    );
