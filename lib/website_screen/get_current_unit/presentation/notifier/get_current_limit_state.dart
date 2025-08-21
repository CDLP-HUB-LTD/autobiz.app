import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/get_current_unit/presentation/model/get_current_limit_response.dart';

class GetCurrentUnitState {
  GetCurrentUnitState({
    required this.getCurrentUnitState,
    required this.getCurrentUnitResponse,
    this.errorMessage,
  });

  final LoadState getCurrentUnitState;
  final GetCurrentUnitResponse? getCurrentUnitResponse;
  final String? errorMessage;
  factory GetCurrentUnitState.initial() {
    return GetCurrentUnitState(
      getCurrentUnitState: LoadState.idle,
      getCurrentUnitResponse: GetCurrentUnitResponse(),
      errorMessage: null,
    );
  }
  GetCurrentUnitState copyWith({
    LoadState? getCurrentUnitState,
    GetCurrentUnitResponse? getCurrentUnitResponse,
    String? errorMessage,
  }) {
    return GetCurrentUnitState(
      getCurrentUnitState: getCurrentUnitState ?? this.getCurrentUnitState,
      getCurrentUnitResponse:
          getCurrentUnitResponse ?? this.getCurrentUnitResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
