import 'package:autobiz_app/transaction_screen/presentation/model/recent_history_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class RecentHistoryState {
  RecentHistoryState({
    required this.recentHistoryState,
    required this.recentHistoryResponse,
    this.errorMessage,
  });

  final LoadState recentHistoryState;
  final RecentHistoryResponse? recentHistoryResponse;
  final String? errorMessage;
  factory RecentHistoryState.initial() {
    return RecentHistoryState(
      recentHistoryState: LoadState.idle,
      recentHistoryResponse: RecentHistoryResponse(),
      errorMessage: null,
    );
  }
  RecentHistoryState copyWith({
    LoadState? recentHistoryState,
    RecentHistoryResponse? recentHistoryResponse,
    String? errorMessage,
  }) {
    return RecentHistoryState(
      recentHistoryState: recentHistoryState ?? this.recentHistoryState,
      recentHistoryResponse:
          recentHistoryResponse ?? this.recentHistoryResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
