import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/get_current_unit/presentation/model/get_current_limit_request.dart';
import 'package:autobiz_app/website_screen/get_current_unit/presentation/notifier/get_current_limit_state.dart';
import 'package:autobiz_app/website_screen/get_current_unit/presentation/repository/get_current_limit_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GetCurrentUnitNotifier extends AutoDisposeNotifier<GetCurrentUnitState> {
  GetCurrentUnitNotifier();

  late final GetCurrentUnitRepository _getCurrentUnitRepository;

  @override
  GetCurrentUnitState build() {
    _getCurrentUnitRepository = ref.read(getCurrentUnitRepositoryProvider);
    return GetCurrentUnitState.initial();
  }

  Future<void> getCurrentUnit({required String domain}) async {
    state = state.copyWith(getCurrentUnitState: LoadState.loading);

    final data = GetCurrentUnitRequest(
      process: "au_mobile_website",
      cmd: "get_current_unit_rate",
      domainName: domain,
    );
    try {
      final value = await _getCurrentUnitRepository.getCurrentUnit(data);
      if (!value.status == true) throw Exception(value.data!.serverMessage);

      state = state.copyWith(
        getCurrentUnitState: LoadState.idle,
        getCurrentUnitResponse: value.data,
      );
      // onSuccess(value.data?.serverMessage ?? '');
    } catch (e) {
      // onError(e.toString());
      state = state.copyWith(getCurrentUnitState: LoadState.idle);
    }
  }
}

final getCurrentUnitNotifierProvider =
    NotifierProvider.autoDispose<GetCurrentUnitNotifier, GetCurrentUnitState>(
      GetCurrentUnitNotifier.new,
    );
