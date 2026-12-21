import 'package:autobiz_app/hosting_screen/presentation/model/refresh_data_request.dart';
import 'package:autobiz_app/hosting_screen/presentation/notifier/refresh_data_state.dart';
import 'package:autobiz_app/hosting_screen/presentation/repository/refresh_data_repository.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RefreshDataNotifier extends AutoDisposeNotifier<RefreshDataState> {
  var _latestRequest = 0;

  @override
  RefreshDataState build() {
    ref.onDispose(() => _latestRequest++);
    return RefreshDataState.initial();
  }

  Future<void> refreshData() async {
    final request = ++_latestRequest;
    final repository = ref.read(refreshDataRepositoryProvider);
    state = state.copyWith(refreshDataState: LoadState.loading);

    final data = RefreshDataRequest(
      process: 'au_mobile_user',
      cmd: 'refresh_data',
    );
    try {
      final response = await repository.refreshData(data);
      if (request != _latestRequest) return;
      state = state.copyWith(
        refreshDataState: LoadState.idle,
        refreshDataResponse: response.status ? response.data : null,
      );
    } catch (_) {
      if (request == _latestRequest) {
        state = state.copyWith(refreshDataState: LoadState.idle);
      }
    }
  }
}

final refreshDataNotifierProvider =
    NotifierProvider.autoDispose<RefreshDataNotifier, RefreshDataState>(
      RefreshDataNotifier.new,
    );
