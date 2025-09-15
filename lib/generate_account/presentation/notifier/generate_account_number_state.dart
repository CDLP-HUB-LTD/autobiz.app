import 'package:autobiz_app/generate_account/presentation/model/generate_account_number_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class GenerateAccountNumberState {
  GenerateAccountNumberState({
    required this.generateAccountNumberState,
    required this.generateAccountNumberResponse,
    this.errorMessage,
  });

  final LoadState generateAccountNumberState;
  final GenerateAccountNumberResponse? generateAccountNumberResponse;
  final String? errorMessage;
  factory GenerateAccountNumberState.initial() {
    return GenerateAccountNumberState(
      generateAccountNumberState: LoadState.idle,
      generateAccountNumberResponse: GenerateAccountNumberResponse(),
      errorMessage: null,
    );
  }
  GenerateAccountNumberState copyWith({
    LoadState? generateAccountNumberState,
    GenerateAccountNumberResponse? generateAccountNumberResponse,
    String? errorMessage,
  }) {
    return GenerateAccountNumberState(
      generateAccountNumberState:
          generateAccountNumberState ?? this.generateAccountNumberState,
      generateAccountNumberResponse:
          generateAccountNumberResponse ?? this.generateAccountNumberResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
