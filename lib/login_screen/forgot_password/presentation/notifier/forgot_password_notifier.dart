import 'package:autobiz_app/login_screen/forgot_password/presentation/model/forgot_password_request.dart';
import 'package:autobiz_app/login_screen/forgot_password/presentation/notifier/forgot_password_state.dart';
import 'package:autobiz_app/login_screen/forgot_password/presentation/repository/forgot_password_repository.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ForgotPasswordNotifier extends AutoDisposeNotifier<ForgotPasswordState> {
  ForgotPasswordNotifier();

  late final ForgotPasswordRepository _forgotPasswordRepository;

  @override
  ForgotPasswordState build() {
    _forgotPasswordRepository = ref.read(forgotPasswordRepositoryProvider);
    return ForgotPasswordState.initial();
  }

  Future<void> forgotPassword({
    required void Function(String message) onSuccess,
    required ForgotPasswordRequest data,
    required void Function(String error) onError,
  }) async {
    state = state.copyWith(forgotPasswordState: LoadState.loading);

    try {
      final value = await _forgotPasswordRepository.forgotPassword(data);
      if (!value.status) {
        throw Exception(value.data?.serverMessage ?? ' failed');
      }
      state = state.copyWith(
        forgotPasswordState: LoadState.success,
        forgotPasswordResponse: value.data,
      );

      onSuccess(value.data?.serverMessage ?? ' successful');
    } catch (e) {
      // Call error callback - UNCOMMENT THIS!
      onError(e.toString());

      state = state.copyWith(forgotPasswordState: LoadState.idle);
    }
  }
}

final forgotPasswordNotifierProvider =
    NotifierProvider.autoDispose<ForgotPasswordNotifier, ForgotPasswordState>(
      ForgotPasswordNotifier.new,
    );
