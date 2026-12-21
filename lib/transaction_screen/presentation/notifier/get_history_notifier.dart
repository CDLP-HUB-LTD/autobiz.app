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

  Future<void> getHistory({required FilterData filterData}) async {
    final request = ++_latestRequest;
    final repository = ref.read(getHistoryRepositoryProvider);
    state = state.copyWith(getHistoryState: LoadState.loading);

    final data = GetHistoryRequest(
      process: "au_mobile_website",
      cmd: "get_all_wallet_history",
      start: 1,
      length: 20,
      filterData: filterData,
    );
    try {
      final value = await repository.getHistory(data);
      if (request != _latestRequest) return;
      if (!value.status) throw StateError('Could not load transactions.');

      state = state.copyWith(
        getHistoryState: LoadState.idle,
        getHistoryResponse: value.data,
      );
      // onSuccess(value.data?.serverMessage ?? '');
    } catch (e) {
      // onError(e.toString());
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
