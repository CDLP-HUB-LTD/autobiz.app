import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/deploy_backend/presentation/model/deploy_backened_response.dart';

class DeployBackendState {
  DeployBackendState({
    required this.deployBackendState,
    required this.deployBackendResponse,
    this.errorMessage,
  });

  final LoadState deployBackendState;
  final DeployBackendResponse? deployBackendResponse;
  final String? errorMessage;
  factory DeployBackendState.initial() {
    return DeployBackendState(
      deployBackendState: LoadState.idle,
      deployBackendResponse: DeployBackendResponse(),
      errorMessage: null,
    );
  }
  DeployBackendState copyWith({
    LoadState? deployBackendState,
    DeployBackendResponse? deployBackendResponse,
    String? errorMessage,
  }) {
    return DeployBackendState(
      deployBackendState: deployBackendState ?? this.deployBackendState,
      deployBackendResponse:
          deployBackendResponse ?? this.deployBackendResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
