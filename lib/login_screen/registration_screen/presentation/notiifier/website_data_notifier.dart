import 'package:autobiz_app/login_screen/registration_screen/presentation/model/website_data_request.dart';
import 'package:autobiz_app/login_screen/registration_screen/presentation/notiifier/website_data_state.dart';
import 'package:autobiz_app/login_screen/registration_screen/presentation/repository/website_data_repository.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WebsiteDataNotifier extends AutoDisposeNotifier<WebsiteDataState> {
  WebsiteDataNotifier();

  late final WebsiteDataRepository _websiteDataRepository;

  @override
  WebsiteDataState build() {
    _websiteDataRepository = ref.read(websiteDataRepositoryProvider);
    return WebsiteDataState.initial();
  }

  Future<void> websiteData() async {
    state = state.copyWith(
      websiteDataState: LoadState.loading,
      errorMessage: '',
    );

    final data = WebsiteDataRequest(
      process: "au_mobile_website",
      cmd: "website_contact_info",
    );
    try {
      final value = await _websiteDataRepository.websiteData(data);
      if (!value.status) {
        throw Exception(value.serverMessage ?? 'Unable to load configuration.');
      }
      if (value.data?.getWebsiteData == null) {
        throw Exception('The server returned no website configuration.');
      }

      state = state.copyWith(
        websiteDataState: LoadState.success,
        websiteDataResponse: value.data,
      );
      // onSuccess(value.data?.serverMessage ?? '');
    } catch (e) {
      state = state.copyWith(
        websiteDataState: LoadState.error,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }
}

final websiteDataNotifierProvider =
    NotifierProvider.autoDispose<WebsiteDataNotifier, WebsiteDataState>(
      WebsiteDataNotifier.new,
    );
