import 'package:autobiz_app/complete_kyc/presentation/model/complete_kyc_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class CompletekycState {
  CompletekycState({
    required this.completekycState,
    required this.completekycResponse,
    this.errorMessage,
  });

  final LoadState completekycState;
  final CompletekycResponse? completekycResponse;
  final String? errorMessage;
  factory CompletekycState.initial() {
    return CompletekycState(
      completekycState: LoadState.idle,
      completekycResponse: CompletekycResponse(),
      errorMessage: null,
    );
  }
  CompletekycState copyWith({
    LoadState? completekycState,
    CompletekycResponse? completekycResponse,
    String? errorMessage,
  }) {
    return CompletekycState(
      completekycState: completekycState ?? this.completekycState,
      completekycResponse: completekycResponse ?? this.completekycResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
