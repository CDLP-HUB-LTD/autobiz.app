import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/deploy_frontend/presentation/model/deploy_frontend_response.dart';

class DeployFrontendState {
  DeployFrontendState({
    required this.deployFrontendState,
    required this.deployFrontendResponse,
    this.errorMessage,
  });

  final LoadState deployFrontendState;
  final DeployFrontendResponse? deployFrontendResponse;
  final String? errorMessage;
  factory DeployFrontendState.initial() {
    return DeployFrontendState(
      deployFrontendState: LoadState.idle,
      deployFrontendResponse: DeployFrontendResponse(),
      errorMessage: null,
    );
  }
  DeployFrontendState copyWith({
    LoadState? deployFrontendState,
    DeployFrontendResponse? deployFrontendResponse,
    String? errorMessage,
  }) {
    return DeployFrontendState(
      deployFrontendState: deployFrontendState ?? this.deployFrontendState,
      deployFrontendResponse:
          deployFrontendResponse ?? this.deployFrontendResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
