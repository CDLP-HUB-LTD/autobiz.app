import 'package:autobiz_app/data/local_data_storage.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_request.dart';
import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_state.dart';
import 'package:autobiz_app/login_screen/presentation/repository/login_screen_repository.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginScreenNotifier extends AutoDisposeNotifier<LoginScreenState> {
  LoginScreenNotifier();

  late final LoginScreenRepository _loginScreenRepository;

  @override
  LoginScreenState build() {
    _loginScreenRepository = ref.read(loginScreenRepositoryProvider);
    return LoginScreenState.initial();
  }

  Future<void> loginScreen({
    required void Function(String message) onSuccess,
    required LoginScreenRequest data,
    required void Function(String error) onError,
  }) async {
    state = state.copyWith(loginScreenState: LoadState.loading);

    try {
      final value = await _loginScreenRepository.loginScreen(data);
      if (!value.status) {
        throw Exception(value.data?.serverMessage ?? 'Login failed');
      }
      // ignore: avoid_print
      print('response: ${value.data}');
      state = state.copyWith(
        loginScreenState: LoadState.success,
        loginScreenResponse: value.data,
      );
      await SecureStorage().saveUserApiKey(value.data!.data!.apiKey.toString());
      await SecureStorage().saveLoginResponse(value.data!);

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
