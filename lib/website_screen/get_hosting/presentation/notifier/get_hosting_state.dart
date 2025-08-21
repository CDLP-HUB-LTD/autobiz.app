import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/model/get_hosting_response.dart';

class GetHostingState {
  GetHostingState({
    required this.getHostingState,
    required this.getHostingResponse,
    this.errorMessage,
  });

  final LoadState getHostingState;
  final GetHostingResponse? getHostingResponse;
  final String? errorMessage;
  factory GetHostingState.initial() {
    return GetHostingState(
      getHostingState: LoadState.idle,
      getHostingResponse: GetHostingResponse(),
    );
  }
  GetHostingState copyWith({
    LoadState? getHostingState,
    GetHostingResponse? getHostingResponse,
    String? errorMessage,
  }) {
    return GetHostingState(
      getHostingState: getHostingState ?? this.getHostingState,
      getHostingResponse: getHostingResponse ?? this.getHostingResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
