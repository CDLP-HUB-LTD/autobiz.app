import 'package:autobiz_app/login_screen/reset_password/presentation/model/reset_password_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class ResetPasswordState {
  ResetPasswordState({
    required this.resetPasswordState,
    required this.resetPasswordResponse,
    this.errorMessage,
  });

  final LoadState resetPasswordState;
  final ResetPasswordResponse? resetPasswordResponse;
  final String? errorMessage;
  factory ResetPasswordState.initial() {
    return ResetPasswordState(
      resetPasswordState: LoadState.idle,
      resetPasswordResponse: ResetPasswordResponse(),
      errorMessage: null,
    );
  }
  ResetPasswordState copyWith({
    LoadState? resetPasswordState,
    ResetPasswordResponse? resetPasswordResponse,
    String? errorMessage,
  }) {
    return ResetPasswordState(
      resetPasswordState: resetPasswordState ?? this.resetPasswordState,
      resetPasswordResponse:
          resetPasswordResponse ?? this.resetPasswordResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
