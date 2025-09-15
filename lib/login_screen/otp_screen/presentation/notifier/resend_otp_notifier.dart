import 'package:autobiz_app/login_screen/otp_screen/presentation/model/resend_otp_request.dart';
import 'package:autobiz_app/login_screen/otp_screen/presentation/notifier/resend_otp_state.dart';
import 'package:autobiz_app/login_screen/otp_screen/presentation/repository/resend_otp_repository.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ResendotpNotifier extends AutoDisposeNotifier<ResendotpState> {
  ResendotpNotifier();

  late final ResendotpRepository _resendotpRepository;

  @override
  ResendotpState build() {
    _resendotpRepository = ref.read(resendotpRepositoryProvider);
    return ResendotpState.initial();
  }

  Future<void> resendotp({
    required void Function(String message) onSuccess,
    required ResendotpRequest data,
    required void Function(String error) onError,
  }) async {
    state = state.copyWith(resendotpState: LoadState.loading);

    try {
      final value = await _resendotpRepository.resendotp(data);
      if (!value.status) {
        throw Exception(value.serverMessage ?? ' failed');
      }
      state = state.copyWith(
        resendotpState: LoadState.success,
        resendotpResponse: value.data,
      );

      onSuccess(value.serverMessage ?? 'otp resent successfully');
    } catch (e) {
      // Call error callback - UNCOMMENT THIS!
      onError(e.toString());

      state = state.copyWith(resendotpState: LoadState.idle);
    }
  }
}

final resendotpNotifierProvider =
    NotifierProvider.autoDispose<ResendotpNotifier, ResendotpState>(
      ResendotpNotifier.new,
    );
