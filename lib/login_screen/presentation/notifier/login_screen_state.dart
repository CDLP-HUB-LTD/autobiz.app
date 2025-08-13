import 'package:autobiz_app/login_screen/presentation/model/login_screen_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class LoginScreenState {
  LoginScreenState({
    required this.loginScreenState,
    required this.loginScreenResponse,
    this.errorMessage,
  });

  final LoadState loginScreenState;
  final LoginScreenResponse? loginScreenResponse;
  final String? errorMessage;
  factory LoginScreenState.initial() {
    return LoginScreenState(
      loginScreenState: LoadState.idle,
      loginScreenResponse: LoginScreenResponse(),
      errorMessage: null,
    );
  }
  LoginScreenState copyWith({
    LoadState? loginScreenState,
    LoginScreenResponse? loginScreenResponse,
    String? errorMessage,
  }) {
    return LoginScreenState(
      loginScreenState: loginScreenState ?? this.loginScreenState,
      loginScreenResponse: loginScreenResponse ?? this.loginScreenResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
