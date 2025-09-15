import 'package:autobiz_app/login_screen/reset_password/presentation/model/reset_password_request.dart';
import 'package:autobiz_app/login_screen/reset_password/presentation/notifier/reset_password_state.dart';
import 'package:autobiz_app/login_screen/reset_password/presentation/repository/reset_password_repository.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ResetPasswordNotifier extends AutoDisposeNotifier<ResetPasswordState> {
  ResetPasswordNotifier();

  late final ResetPasswordRepository _resetPasswordRepository;

  @override
  ResetPasswordState build() {
    _resetPasswordRepository = ref.read(resetPasswordRepositoryProvider);
    return ResetPasswordState.initial();
  }

  Future<void> resetPassword({
    required void Function(String message) onSuccess,
    required ResetPasswordRequest data,
    required void Function(String error) onError,
  }) async {
    state = state.copyWith(resetPasswordState: LoadState.loading);

    try {
      final value = await _resetPasswordRepository.resetPassword(data);
      if (!value.status) {
        throw Exception(value.data?.serverMessage ?? ' Password reset failed');
      }
      state = state.copyWith(
        resetPasswordState: LoadState.success,
        resetPasswordResponse: value.data,
      );

      onSuccess(value.data?.serverMessage ?? ' Password reset successfully');
    } catch (e) {
      // Call error callback - UNCOMMENT THIS!
      onError(e.toString());

      state = state.copyWith(resetPasswordState: LoadState.idle);
    }
  }
}

final resetPasswordNotifierProvider =
    NotifierProvider.autoDispose<ResetPasswordNotifier, ResetPasswordState>(
      ResetPasswordNotifier.new,
    );
