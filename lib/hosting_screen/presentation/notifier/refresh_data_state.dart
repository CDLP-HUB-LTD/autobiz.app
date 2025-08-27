import 'package:autobiz_app/hosting_screen/presentation/model/refresh_data_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class RefreshDataState {
  RefreshDataState({
    required this.refreshDataState,
    required this.refreshDataResponse,
    this.errorMessage,
  });

  final LoadState refreshDataState;
  final RefreshDataResponse? refreshDataResponse;
  final String? errorMessage;
  factory RefreshDataState.initial() {
    return RefreshDataState(
      refreshDataState: LoadState.idle,
      refreshDataResponse: RefreshDataResponse(),
      errorMessage: null,
    );
  }
  RefreshDataState copyWith({
    LoadState? refreshDataState,
    RefreshDataResponse? refreshDataResponse,
    String? errorMessage,
  }) {
    return RefreshDataState(
      refreshDataState: refreshDataState ?? this.refreshDataState,
      refreshDataResponse: refreshDataResponse ?? this.refreshDataResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
