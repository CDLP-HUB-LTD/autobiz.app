import 'package:autobiz_app/login_screen/otp_screen/presentation/model/resend_otp_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class ResendotpState {
  ResendotpState({
    required this.resendotpState,
    required this.resendotpResponse,
    this.errorMessage,
  });

  final LoadState resendotpState;
  final ResendotpResponse? resendotpResponse;
  final String? errorMessage;
  factory ResendotpState.initial() {
    return ResendotpState(
      resendotpState: LoadState.idle,
      resendotpResponse: ResendotpResponse(),
      errorMessage: null,
    );
  }
  ResendotpState copyWith({
    LoadState? resendotpState,
    ResendotpResponse? resendotpResponse,
    String? errorMessage,
  }) {
    return ResendotpState(
      resendotpState: resendotpState ?? this.resendotpState,
      resendotpResponse: resendotpResponse ?? this.resendotpResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
