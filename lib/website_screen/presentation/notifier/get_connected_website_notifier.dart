import 'dart:developer';
import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/presentation/model/get_connected_website_request.dart';
import 'package:autobiz_app/website_screen/presentation/notifier/get_connected_website_state.dart';
import 'package:autobiz_app/website_screen/presentation/repository/get_connected_website_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GetConnectedWebsiteNotifier
    extends AutoDisposeNotifier<GetConnectedWebsiteState> {
  GetConnectedWebsiteNotifier();

  late final GetConnectedWebsiteRepository _getConnectedWebsiteRepository;

  @override
  GetConnectedWebsiteState build() {
    _getConnectedWebsiteRepository = ref.read(
      getConnectedWebsiteRepositoryProvider,
    );
    return GetConnectedWebsiteState.initial();
  }

  Future<void> getConnectedWebsite() async {
    log(' NOTIFIER: Starting getConnectedWebsite');

    state = state.copyWith(getConnectedWebsiteState: LoadState.loading);

    final data = GetConnectedWebsiteRequest(
      process: "au_mobile_website",
      cmd: "get_connected_website",
    );

    log('🔄 NOTIFIER: Request data: ${data.toJson()}');

    try {
      final value = await _getConnectedWebsiteRepository.getConnectedWebsite(
        data,
      );

      log('=== NOTIFIER: Repository response ===');
      log('value.status: ${value.status}');
      log('value.data != null: ${value.data != null}');
      log('value.data?.status: ${value.data?.status}');
      log('value.data?.serverMessage: ${value.data?.serverMessage}');
      log('value.data?.data?.length: ${value.data?.data?.length}');
      log('================================');

      //  REMOVED: This was causing the issue!
      // if (!value.status == true)
      //   throw Exception(value.data?.serverMessage ?? 'Unknown error');

      // ✅ FIXED: Always set the data, let UI decide what to show
      // Even if API returns status: false, we still want to show the "no websites" state
      // instead of an error state

      if (value.data != null) {
        log(' NOTIFIER: Setting data to state');

        state = state.copyWith(
          getConnectedWebsiteState: LoadState.idle,
          getConnectedWebsiteResponse: value.data,
          errorMessage: null, // Clear any previous errors
        );

        // Log what we're setting in the state
        log(
          'State updated - websites count: ${state.getConnectedWebsiteResponse?.data?.length ?? 0}',
        );

        if (state.getConnectedWebsiteResponse?.data?.isNotEmpty == true) {
          log('🎉 NOTIFIER: Found websites in state!');
          for (
            int i = 0;
            i < state.getConnectedWebsiteResponse!.data!.length;
            i++
          ) {
            final website = state.getConnectedWebsiteResponse!.data![i];
            log('  Website $i: ${website.domainName}');
          }
        } else {
          log('😞 NOTIFIER: No websites in state (showing empty state)');
        }
      } else {
        // Only throw error if we truly can't get any data
        log(' NOTIFIER: No data received from repository');
        throw Exception('No data received from server');
      }
    } catch (e, stackTrace) {
      log(' NOTIFIER: Error occurred: $e');
      log('Stack trace: $stackTrace');

      state = state.copyWith(
        getConnectedWebsiteState: LoadState.error,
        errorMessage: e.toString(),
      );
    }
  }
}

final getConnectedWebsiteNotifierProvider =
    NotifierProvider.autoDispose<
      GetConnectedWebsiteNotifier,
      GetConnectedWebsiteState
    >(GetConnectedWebsiteNotifier.new);
