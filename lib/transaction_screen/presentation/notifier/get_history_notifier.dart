import 'package:autobiz_app/transaction_screen/presentation/model/get_history_request.dart';
import 'package:autobiz_app/transaction_screen/presentation/notifier/get_history_state.dart';
import 'package:autobiz_app/transaction_screen/presentation/repository/get_history_repository.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GetHistoryNotifier extends AutoDisposeNotifier<GetHistoryState> {
  GetHistoryNotifier();

  late final GetHistoryRepository _getHistoryRepository;

  @override
  GetHistoryState build() {
    _getHistoryRepository = ref.read(getHistoryRepositoryProvider);
    return GetHistoryState.initial();
  }

  Future<void> getHistory({required dynamic filterData}) async {
    state = state.copyWith(getHistoryState: LoadState.loading);

    final data = GetHistoryRequest(
      process: "au_mobile_website",
      cmd: "get_all_wallet_history",
      start: 1,
      length: 20,
      filterData: filterData,
    );
    try {
      final value = await _getHistoryRepository.getHistory(data);
      if (!value.status == true) throw Exception(value.data!.serverMessage);

      state = state.copyWith(
        getHistoryState: LoadState.idle,
        getHistoryResponse: value.data,
      );
      // onSuccess(value.data?.serverMessage ?? '');
    } catch (e) {
      // onError(e.toString());
      state = state.copyWith(getHistoryState: LoadState.idle);
    }
  }
}

final getHistoryNotifierProvider =
    NotifierProvider.autoDispose<GetHistoryNotifier, GetHistoryState>(
      GetHistoryNotifier.new,
    );
