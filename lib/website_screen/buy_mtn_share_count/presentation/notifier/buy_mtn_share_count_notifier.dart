import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/buy_mtn_share_count/presentation/model/buy_mtn_share_count_request.dart';
import 'package:autobiz_app/website_screen/buy_mtn_share_count/presentation/notifier/buy_mtn_share_count_state.dart';
import 'package:autobiz_app/website_screen/buy_mtn_share_count/presentation/repository/buy_mtn_share_count_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BuyMtnShareCountNotifier
    extends AutoDisposeNotifier<BuyMtnShareCountState> {
  BuyMtnShareCountNotifier();

  late final BuyMtnShareCountRepository _buyMtnShareCountRepository;

  @override
  BuyMtnShareCountState build() {
    _buyMtnShareCountRepository = ref.read(buyMtnShareCountRepositoryProvider);
    return BuyMtnShareCountState.initial();
  }

  Future<void> buyMtnShareCount({
    required void Function(String message) onSuccess,
    required BuyMtnShareCountRequest data,
    required void Function(String error) onError,
  }) async {
    state = state.copyWith(buyMtnShareCountState: LoadState.loading);

    try {
      final value = await _buyMtnShareCountRepository.buyMtnShareCount(data);
      if (!value.status) {
        throw Exception(value.data?.serverMessage ?? 'failed');
      }
      state = state.copyWith(
        buyMtnShareCountState: LoadState.success,
        buyMtnShareCountResponse: value.data,
      );

      onSuccess(value.data?.serverMessage ?? ' successful');
    } catch (e) {
      // Call error callback - UNCOMMENT THIS!
      onError(e.toString());

      state = state.copyWith(buyMtnShareCountState: LoadState.idle);
    }
  }
}

final buyMtnShareCountNotifierProvider =
    NotifierProvider.autoDispose<
      BuyMtnShareCountNotifier,
      BuyMtnShareCountState
    >(BuyMtnShareCountNotifier.new);
