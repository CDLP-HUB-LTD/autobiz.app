import 'package:autobiz_app/transaction_screen/presentation/model/get_history_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class GetHistoryState {
  GetHistoryState({
    required this.getHistoryState,
    required this.getHistoryResponse,
    this.errorMessage,
  });

  final LoadState getHistoryState;
  final GetHistoryResponse? getHistoryResponse;
  final String? errorMessage;
  factory GetHistoryState.initial() {
    return GetHistoryState(
      getHistoryState: LoadState.idle,
      getHistoryResponse: GetHistoryResponse(),
      errorMessage: null,
    );
  }
  GetHistoryState copyWith({
    LoadState? getHistoryState,
    GetHistoryResponse? getHistoryResponse,
    String? errorMessage,
  }) {
    return GetHistoryState(
      getHistoryState: getHistoryState ?? this.getHistoryState,
      getHistoryResponse: getHistoryResponse ?? this.getHistoryResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
