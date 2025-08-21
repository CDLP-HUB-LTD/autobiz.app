import 'package:autobiz_app/transaction_screen/presentation/model/recent_history_request.dart';
import 'package:autobiz_app/transaction_screen/presentation/notifier/recent_history_state.dart';
import 'package:autobiz_app/transaction_screen/presentation/repository/recent_history_repository.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RecentHistoryNotifier extends AutoDisposeNotifier<RecentHistoryState> {
  RecentHistoryNotifier();

  late final RecentHistoryRepository _recentHistoryRepository;

  @override
  RecentHistoryState build() {
    _recentHistoryRepository = ref.read(recentHistoryRepositoryProvider);
    return RecentHistoryState.initial();
  }

  Future<void> recentHistory() async {
    state = state.copyWith(recentHistoryState: LoadState.loading);

    final data = RecentHistoryRequest(
      process: "au_mobile_website",
      cmd: "get_recent_history",
    );
    try {
      final value = await _recentHistoryRepository.recentHistory(data);
      if (!value.status == true) throw Exception(value.data!.serverMessage);

      state = state.copyWith(
        recentHistoryState: LoadState.idle,
        recentHistoryResponse: value.data,
      );
      // onSuccess(value.data?.serverMessage ?? '');
    } catch (e) {
      // onError(e.toString());
      state = state.copyWith(recentHistoryState: LoadState.idle);
    }
  }
}

final recentHistoryNotifierProvider =
    NotifierProvider.autoDispose<RecentHistoryNotifier, RecentHistoryState>(
      RecentHistoryNotifier.new,
    );
