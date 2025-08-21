import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/presentation/model/get_connected_website_response.dart';

class GetConnectedWebsiteState {
  GetConnectedWebsiteState({
    required this.getConnectedWebsiteState,
    required this.getConnectedWebsiteResponse,
    this.errorMessage,
  });

  final LoadState getConnectedWebsiteState;
  final GetConnectedWebsiteResponse? getConnectedWebsiteResponse;
  final String? errorMessage;
  factory GetConnectedWebsiteState.initial() {
    return GetConnectedWebsiteState(
      getConnectedWebsiteState: LoadState.idle,
      getConnectedWebsiteResponse: GetConnectedWebsiteResponse(),
    );
  }
  GetConnectedWebsiteState copyWith({
    LoadState? getConnectedWebsiteState,
    GetConnectedWebsiteResponse? getConnectedWebsiteResponse,
    String? errorMessage,
  }) {
    return GetConnectedWebsiteState(
      getConnectedWebsiteState:
          getConnectedWebsiteState ?? this.getConnectedWebsiteState,
      getConnectedWebsiteResponse:
          getConnectedWebsiteResponse ?? this.getConnectedWebsiteResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
