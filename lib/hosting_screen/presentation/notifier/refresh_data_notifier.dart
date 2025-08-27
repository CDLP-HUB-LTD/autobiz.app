import 'package:autobiz_app/hosting_screen/presentation/model/refresh_data_request.dart';
import 'package:autobiz_app/hosting_screen/presentation/notifier/refresh_data_state.dart';
import 'package:autobiz_app/hosting_screen/presentation/repository/refresh_data_repository.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RefreshDataNotifier extends AutoDisposeNotifier<RefreshDataState> {
  RefreshDataNotifier();

  late final RefreshDataRepository _refreshDataRepository;

  @override
  RefreshDataState build() {
    _refreshDataRepository = ref.read(refreshDataRepositoryProvider);
    return RefreshDataState.initial();
  }

  Future<void> refreshData() async {
    state = state.copyWith(refreshDataState: LoadState.loading);

    final data = RefreshDataRequest(
      process: "au_mobile_user",
      cmd: "refresh_data",
    );
    try {
      final value = await _refreshDataRepository.refreshData(data);
      if (!value.status == true) throw Exception(value.data!.serverMessage);

      state = state.copyWith(
        refreshDataState: LoadState.idle,
        refreshDataResponse: value.data,
      );
      // onSuccess(value.data?.serverMessage ?? '');
    } catch (e) {
      // onError(e.toString());
      state = state.copyWith(refreshDataState: LoadState.idle);
    }
  }
}

final refreshDataNotifierProvider =
    NotifierProvider.autoDispose<RefreshDataNotifier, RefreshDataState>(
      RefreshDataNotifier.new,
    );
