import 'package:autobiz_app/login_screen/registration_screen/presentation/model/registration_screen_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class RegistrationScreenState {
  RegistrationScreenState({
    required this.registrationScreenState,
    required this.registrationScreenResponse,
    this.errorMessage,
  });

  final LoadState registrationScreenState;
  final RegistrationScreenResponse? registrationScreenResponse;
  final String? errorMessage;
  factory RegistrationScreenState.initial() {
    return RegistrationScreenState(
      registrationScreenState: LoadState.idle,
      registrationScreenResponse: RegistrationScreenResponse(),
      errorMessage: null,
    );
  }
  RegistrationScreenState copyWith({
    LoadState? registrationScreenState,
    RegistrationScreenResponse? registrationScreenResponse,
    String? errorMessage,
  }) {
    return RegistrationScreenState(
      registrationScreenState:
          registrationScreenState ?? this.registrationScreenState,
      registrationScreenResponse:
          registrationScreenResponse ?? this.registrationScreenResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
