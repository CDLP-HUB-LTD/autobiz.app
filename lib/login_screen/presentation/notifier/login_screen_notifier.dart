import 'package:autobiz_app/data/local_data_storage.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_response.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_request.dart';
import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_state.dart';
import 'package:autobiz_app/login_screen/presentation/repository/login_screen_repository.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginScreenNotifier extends AutoDisposeNotifier<LoginScreenState> {
  LoginScreenNotifier();

  @override
  LoginScreenState build() {
    return LoginScreenState.initial();
  }

  Future<void> restoreSession(LoginScreenResponse login) async {
    final token = login.data?.apiKey;
    if (token == null || token.isEmpty) {
      throw StateError('Sign-in returned no session token.');
    }
    final storage = ref.read(localStorageProvider);
    await storage.saveUserApiKey(token);
    await storage.saveLoginResponse(login);
    state = state.copyWith(
      loginScreenState: LoadState.success,
      loginScreenResponse: login,
    );
  }

  Future<void> loginScreen({
    required void Function(String message) onSuccess,
    required LoginScreenRequest data,
    required void Function(String error) onError,
  }) async {
    state = state.copyWith(loginScreenState: LoadState.loading);

    try {
      final value = await ref
          .read(loginScreenRepositoryProvider)
          .loginScreen(data);
      if (!value.status) {
        throw Exception(value.data?.serverMessage ?? 'Login failed');
      }
      final login = value.data;
      if (login == null) throw StateError('Login returned no account.');
      final storage = ref.read(localStorageProvider);
      await restoreSession(login);
      try {
        final enrolled = await storage.getBiometricLogin();
        if (enrolled != null) {
          final username = login.data?.username;
          if (username != null && username == enrolled.data?.username) {
            await storage.saveBiometricLogin(login);
          } else {
            await storage.clearBiometricLogin();
          }
        }
      } catch (_) {
        // A device storage issue must not block password sign-in.
      }

      onSuccess(value.data?.serverMessage ?? 'Login successful');
    } catch (e) {
      // Call error callback - UNCOMMENT THIS!
      onError(e.toString());

      state = state.copyWith(loginScreenState: LoadState.idle);
    }
  }
}

final loginScreenNotifierProvider =
    NotifierProvider.autoDispose<LoginScreenNotifier, LoginScreenState>(
      LoginScreenNotifier.new,
    );
