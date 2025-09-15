import 'package:autobiz_app/login_screen/forgot_password/presentation/model/forgot_password_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class ForgotPasswordState {
  ForgotPasswordState({
    required this.forgotPasswordState,
    required this.forgotPasswordResponse,
    this.errorMessage,
  });

  final LoadState forgotPasswordState;
  final ForgotPasswordResponse? forgotPasswordResponse;
  final String? errorMessage;
  factory ForgotPasswordState.initial() {
    return ForgotPasswordState(
      forgotPasswordState: LoadState.idle,
      forgotPasswordResponse: ForgotPasswordResponse(),
      errorMessage: null,
    );
  }
  ForgotPasswordState copyWith({
    LoadState? forgotPasswordState,
    ForgotPasswordResponse? forgotPasswordResponse,
    String? errorMessage,
  }) {
    return ForgotPasswordState(
      forgotPasswordState: forgotPasswordState ?? this.forgotPasswordState,
      forgotPasswordResponse:
          forgotPasswordResponse ?? this.forgotPasswordResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
