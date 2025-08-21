import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/buy_mtn_share_count/presentation/model/buy_mtn_share_count_response.dart';

class BuyMtnShareCountState {
  BuyMtnShareCountState({
    required this.buyMtnShareCountState,
    required this.buyMtnShareCountResponse,
    this.errorMessage,
  });

  final LoadState buyMtnShareCountState;
  final BuyMtnShareCountResponse? buyMtnShareCountResponse;
  final String? errorMessage;
  factory BuyMtnShareCountState.initial() {
    return BuyMtnShareCountState(
      buyMtnShareCountState: LoadState.idle,
      buyMtnShareCountResponse: BuyMtnShareCountResponse(),
      errorMessage: null,
    );
  }
  BuyMtnShareCountState copyWith({
    LoadState? buyMtnShareCountState,
    BuyMtnShareCountResponse? buyMtnShareCountResponse,
    String? errorMessage,
  }) {
    return BuyMtnShareCountState(
      buyMtnShareCountState:
          buyMtnShareCountState ?? this.buyMtnShareCountState,
      buyMtnShareCountResponse:
          buyMtnShareCountResponse ?? this.buyMtnShareCountResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
