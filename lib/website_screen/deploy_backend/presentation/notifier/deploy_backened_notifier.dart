import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/deploy_backend/presentation/model/deploy_backened_request.dart';
import 'package:autobiz_app/website_screen/deploy_backend/presentation/notifier/deploy_backened_state.dart';
import 'package:autobiz_app/website_screen/deploy_backend/presentation/repository/deploy_backened_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeployBackendNotifier extends AutoDisposeNotifier<DeployBackendState> {
  DeployBackendNotifier();

  late final DeployBackendRepository _deployBackendRepository;

  @override
  DeployBackendState build() {
    _deployBackendRepository = ref.read(deployBackendRepositoryProvider);
    return DeployBackendState.initial();
  }

  Future<void> deployBackend({
    required void Function(String message) onSuccess,
    required DeployBackendRequest data,
    required void Function(String error) onError,
  }) async {
    state = state.copyWith(deployBackendState: LoadState.loading);

    try {
      final value = await _deployBackendRepository.deployBackened(data);
      if (!value.status) {
        throw Exception(value.data?.serverMessage ?? 'failed');
      }
      state = state.copyWith(
        deployBackendState: LoadState.success,
        deployBackendResponse: value.data,
      );

      onSuccess(value.data?.serverMessage ?? 'successful');
    } catch (e) {
      // Call error callback - UNCOMMENT THIS!
      onError(e.toString());

      state = state.copyWith(deployBackendState: LoadState.idle);
    }
  }
}

final deployBackendNotifierProvider =
    NotifierProvider.autoDispose<DeployBackendNotifier, DeployBackendState>(
      DeployBackendNotifier.new,
    );
