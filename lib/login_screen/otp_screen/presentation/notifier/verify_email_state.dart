import 'package:autobiz_app/login_screen/otp_screen/presentation/model/verify_email_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class VerifyEmailState {
  VerifyEmailState({
    required this.verifyEmailState,
    required this.verifyEmailResponse,
    this.errorMessage,
  });

  final LoadState verifyEmailState;
  final VerifyEmailResponse? verifyEmailResponse;
  final String? errorMessage;
  factory VerifyEmailState.initial() {
    return VerifyEmailState(
      verifyEmailState: LoadState.idle,
      verifyEmailResponse: VerifyEmailResponse(),
      errorMessage: null,
    );
  }
  VerifyEmailState copyWith({
    LoadState? verifyEmailState,
    VerifyEmailResponse? verifyEmailResponse,
    String? errorMessage,
  }) {
    return VerifyEmailState(
      verifyEmailState: verifyEmailState ?? this.verifyEmailState,
      verifyEmailResponse: verifyEmailResponse ?? this.verifyEmailResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
