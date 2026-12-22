import 'package:autobiz_app/data/local_data_storage.dart';
import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/hosting_screen/presentation/model/refresh_data_request.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_response.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

bool get supportsBiometricSignIn =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

class BiometricSignIn {
  BiometricSignIn(this._storage, this._client);

  final SecureStorage _storage;
  final RestClient _client;
  final _authentication = LocalAuthentication();

  Future<bool> isEnabled() async => await _storage.getBiometricLogin() != null;

  Future<bool> _authenticate(String reason) async {
    if (!supportsBiometricSignIn ||
        (await _authentication.getAvailableBiometrics()).isEmpty) {
      throw const FormatException(
        'Set up a fingerprint or face recognition in your device settings first.',
      );
    }
    return _authentication.authenticate(
      localizedReason: reason,
      options: const AuthenticationOptions(
        biometricOnly: true,
        stickyAuth: true,
      ),
    );
  }

  Future<bool> enable(LoginScreenResponse login) async {
    if (login.data?.apiKey?.isNotEmpty != true) {
      throw const FormatException(
        'Sign in with your password before enabling biometrics.',
      );
    }
    if (!await _authenticate('Enable biometric sign-in for AutoBiz')) {
      return false;
    }
    await _storage.saveBiometricLogin(login);
    return true;
  }

  Future<void> disable() => _storage.clearBiometricLogin();

  Future<LoginScreenResponse?> signIn() async {
    final login = await _storage.getBiometricLogin();
    final token = login?.data?.apiKey;
    if (token == null || token.isEmpty) {
      throw const FormatException(
        'Sign in with your password first, then enable biometric sign-in in Profile.',
      );
    }
    if (login?.data?.restrictedPushOnly == true) {
      throw const FormatException(
        'Sign in with your password to open the notification feed.',
      );
    }
    if (!await _authenticate('Sign in to AutoBiz')) return null;
    final response = await _client.refreshDataRequest(
      RefreshDataRequest(process: 'au_mobile_user', cmd: 'refresh_data'),
      bearerToken: token,
    );
    if (response.status != true) {
      throw const FormatException(
        'Your saved session could not be verified. Sign in with your password.',
      );
    }
    return login;
  }
}

final biometricSignInProvider = Provider(
  (ref) => BiometricSignIn(
    ref.watch(localStorageProvider),
    ref.watch(restClientProvider),
  ),
);
