import 'package:autobiz_app/login_screen/registration_screen/presentation/model/website_data_response.dart';
import 'package:autobiz_app/utils/enums.dart';

class WebsiteDataState {
  WebsiteDataState({
    required this.websiteDataState,
    required this.websiteDataResponse,
    this.errorMessage,
  });

  final LoadState websiteDataState;
  final WebsiteDataResponse? websiteDataResponse;
  final String? errorMessage;
  factory WebsiteDataState.initial() {
    return WebsiteDataState(
      websiteDataState: LoadState.idle,
      websiteDataResponse: WebsiteDataResponse(),
      errorMessage: null,
    );
  }
  WebsiteDataState copyWith({
    LoadState? websiteDataState,
    WebsiteDataResponse? websiteDataResponse,
    String? errorMessage,
  }) {
    return WebsiteDataState(
      websiteDataState: websiteDataState ?? this.websiteDataState,
      websiteDataResponse: websiteDataResponse ?? this.websiteDataResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
