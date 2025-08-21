import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/model/purchase_hosting_request.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/notifier/purchase_hosting_state.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/repository/purchase_hosting_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PurchaseHostingNotifier
    extends AutoDisposeNotifier<PurchaseHostingState> {
  PurchaseHostingNotifier();

  late final PurchaseHostingRepository _purchaseHostingRepository;

  @override
  PurchaseHostingState build() {
    _purchaseHostingRepository = ref.read(purchaseHostingRepositoryProvider);
    return PurchaseHostingState.initial();
  }

  Future<void> purchaseHosting({
    required void Function(String message) onSuccess,
    required PurchaseHostingRequest data,
    required void Function(String error) onError,
  }) async {
    state = state.copyWith(purchaseHostingState: LoadState.loading);

    try {
      final value = await _purchaseHostingRepository.purchaseHosting(data);
      if (!value.status) {
        throw Exception(value.data?.serverMessage ?? ' failed');
      }
      state = state.copyWith(
        purchaseHostingState: LoadState.success,
        purchaseHostingResponse: value.data,
      );

      onSuccess(value.data?.serverMessage ?? ' successful');
    } catch (e) {
      // Call error callback - UNCOMMENT THIS!
      onError(e.toString());

      state = state.copyWith(purchaseHostingState: LoadState.idle);
    }
  }
}

final purchaseHostingNotifierProvider =
    NotifierProvider.autoDispose<PurchaseHostingNotifier, PurchaseHostingState>(
      PurchaseHostingNotifier.new,
    );
