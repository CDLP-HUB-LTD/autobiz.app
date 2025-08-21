import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/model/get_hosting_request.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/notifier/get_hosting_state.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/repository/get_hosting_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GetHostingNotifier extends AutoDisposeNotifier<GetHostingState> {
  GetHostingNotifier();

  late final GetHostingRepository _getHostingRepository;

  @override
  GetHostingState build() {
    _getHostingRepository = ref.read(getHostingRepositoryProvider);
    return GetHostingState.initial();
  }

  Future<void> getHosting({required String domain}) async {
    state = state.copyWith(getHostingState: LoadState.loading);

    final data = GetHostingRequest(
      process: "au_mobile_website",
      cmd: "get_available_hosting",
      domainName: domain,
    );

    try {
      final value = await _getHostingRepository.getHosting(data);

      // Check if the API call was successful
      if (value.status == false || value.data == null) {
        throw Exception(
          value.data?.serverMessage ?? 'Failed to fetch hosting data',
        );
      }

      // Success case - update state with the response data
      state = state.copyWith(
        getHostingState: LoadState.idle,
        getHostingResponse: value.data,
        errorMessage: null, // Clear any previous errors
      );
    } catch (e) {
      // Error case - update state with error
      state = state.copyWith(
        getHostingState: LoadState.idle,
        errorMessage: e.toString(),
        getHostingResponse: null, // Clear previous data on error
      );
    }
  }
}

final getHostingNotifierProvider =
    NotifierProvider.autoDispose<GetHostingNotifier, GetHostingState>(
      GetHostingNotifier.new,
    );
