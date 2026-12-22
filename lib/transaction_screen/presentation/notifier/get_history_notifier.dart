import 'package:autobiz_app/transaction_screen/presentation/model/get_history_request.dart';
import 'package:autobiz_app/transaction_screen/presentation/notifier/get_history_state.dart';
import 'package:autobiz_app/transaction_screen/presentation/repository/get_history_repository.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GetHistoryNotifier extends AutoDisposeNotifier<GetHistoryState> {
  var _latestRequest = 0;

  @override
  GetHistoryState build() {
    ref.onDispose(() => _latestRequest++);
    return GetHistoryState.initial();
  }

  Future<void> getHistory({
    required FilterData filterData,
    bool more = false,
  }) async {
    final previous = state.getHistoryResponse;
    if (more &&
        (previous?.hasMore != true ||
            state.getHistoryState.isLoadMore ||
            state.getHistoryState.isLoading)) {
      return;
    }
    final page = more ? previous!.page + 1 : 1;
    final request = ++_latestRequest;
    final repository = ref.read(getHistoryRepositoryProvider);
    state = more
        ? state.copyWith(getHistoryState: LoadState.loadmore)
        : GetHistoryState.initial().copyWith(
            getHistoryState: LoadState.loading,
          );

    final data = GetHistoryRequest(
      process: "au_mobile_website",
      cmd: filterData.archiveMonth == null
          ? "get_all_wallet_history"
          : "get_archived_wallet_history",
      start: page,
      length: 20,
      filterData: filterData,
    );
    try {
      final value = await repository.getHistory(data);
      if (request != _latestRequest) return;
      if (!value.status) throw StateError('Could not load transactions.');

      final response = value.data;
      if (response == null ||
          response.page != page ||
          response.archiveMonth != filterData.archiveMonth) {
        throw StateError('Unexpected page.');
      }
      state = state.copyWith(
        getHistoryState: LoadState.idle,
        getHistoryResponse: more
            ? response.copyWith(data: [...?previous?.data, ...?response.data])
            : response,
      );
    } catch (_) {
      if (request == _latestRequest) {
        state = state.copyWith(getHistoryState: LoadState.error);
      }
    }
  }
}

final getHistoryNotifierProvider =
    NotifierProvider.autoDispose<GetHistoryNotifier, GetHistoryState>(
      GetHistoryNotifier.new,
    );

final activityHistoryNotifierProvider =
    NotifierProvider.autoDispose<GetHistoryNotifier, GetHistoryState>(
      GetHistoryNotifier.new,
    );
