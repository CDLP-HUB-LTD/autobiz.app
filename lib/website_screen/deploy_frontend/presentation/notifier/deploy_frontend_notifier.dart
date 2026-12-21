import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/deploy_frontend/presentation/model/deploy_frontend_request.dart';
import 'package:autobiz_app/website_screen/deploy_frontend/presentation/notifier/deploy_frontend_state.dart';
import 'package:autobiz_app/website_screen/deploy_frontend/presentation/repository/deploy_frontend_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeployFrontendNotifier extends AutoDisposeNotifier<DeployFrontendState> {
  DeployFrontendNotifier();

  late final DeployFrontendRepository _deployFrontendRepository;

  @override
  DeployFrontendState build() {
    _deployFrontendRepository = ref.read(deployFrontendRepositoryProvider);
    return DeployFrontendState.initial();
  }

  Future<void> deployFrontend({
    required void Function(String message) onSuccess,
    required DeployFrontendRequest data,
    required void Function(String error) onError,
  }) async {
    state = state.copyWith(deployFrontendState: LoadState.loading);

    try {
      final value = await _deployFrontendRepository.deployFrontend(data);
      if (!value.status) {
        throw Exception(
          value.serverMessage ??
              value.data?.serverMessage ??
              'Deployment request failed.',
        );
      }
      state = state.copyWith(
        deployFrontendState: LoadState.success,
        deployFrontendResponse: value.data,
      );

      onSuccess(
        value.data?.serverMessage ??
            'The server accepted the deployment request.',
      );
    } catch (e) {
      // Call error callback - UNCOMMENT THIS!
      onError(e.toString());

      state = state.copyWith(deployFrontendState: LoadState.idle);
    }
  }
}

final deployFrontendNotifierProvider =
    NotifierProvider.autoDispose<DeployFrontendNotifier, DeployFrontendState>(
      DeployFrontendNotifier.new,
    );
