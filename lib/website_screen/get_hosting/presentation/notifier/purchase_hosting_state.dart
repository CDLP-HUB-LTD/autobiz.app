import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/model/purchase_hosting_response.dart';

class PurchaseHostingState {
  PurchaseHostingState({
    required this.purchaseHostingState,
    required this.purchaseHostingResponse,
    this.errorMessage,
  });

  final LoadState purchaseHostingState;
  final PurchaseHostingResponse? purchaseHostingResponse;
  final String? errorMessage;
  factory PurchaseHostingState.initial() {
    return PurchaseHostingState(
      purchaseHostingState: LoadState.idle,
      purchaseHostingResponse: PurchaseHostingResponse(),
      errorMessage: null,
    );
  }
  PurchaseHostingState copyWith({
    LoadState? purchaseHostingState,
    PurchaseHostingResponse? purchaseHostingResponse,
    String? errorMessage,
  }) {
    return PurchaseHostingState(
      purchaseHostingState: purchaseHostingState ?? this.purchaseHostingState,
      purchaseHostingResponse:
          purchaseHostingResponse ?? this.purchaseHostingResponse,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
