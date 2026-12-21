import 'dart:convert';

import 'package:autobiz_app/core/config/exception/logger.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_response.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  SecureStorage._();

  // Singleton instance
  static final SecureStorage _instance = SecureStorage._();

  // Factory constructor to return the same instance every time
  factory SecureStorage() => _instance;

  final _storage = const FlutterSecureStorage(
    // iOptions: IOSOptions.defaultOptions,
    // aOptions: AndroidOptions.defaultOptions,
  );

  Future<void> saveUserApiKey(String apiKey) async {
    await _storage.write(key: "api_key", value: apiKey);
  }

  Future<String?> getUserApiKey() async {
    String? value = await _storage.read(key: "api_key");

    return value;
  }

  Future<void> saveLoginResponse(LoginScreenResponse loginResponse) async {
    try {
      String jsonString = jsonEncode(loginResponse.toJson());
      await _storage.write(key: 'login_response', value: jsonString);
    } catch (e) {
      debugPrint('Error saving login response: $e');
    }
  }

  Future<LoginScreenResponse?> getLoginResponse() async {
    try {
      String? jsonString = await _storage.read(key: 'login_response');
      Map<String, dynamic> jsonMap = jsonDecode(jsonString!);
      return LoginScreenResponse.fromJson(jsonMap);
    } catch (e) {
      debugPrint('Error retrieving login response: $e');
    }
    return null;
  }

  static const _biometricLoginKey = 'biometric_login';

  Future<void> saveBiometricLogin(LoginScreenResponse login) => _storage.write(
    key: _biometricLoginKey,
    value: jsonEncode(login.toJson()),
  );

  Future<LoginScreenResponse?> getBiometricLogin() async {
    final value = await _storage.read(key: _biometricLoginKey);
    if (value == null) return null;
    return LoginScreenResponse.fromJson(
      jsonDecode(value) as Map<String, dynamic>,
    );
  }

  Future<void> clearBiometricLogin() =>
      _storage.delete(key: _biometricLoginKey);

  Future<void> clearSession() async {
    await _storage.delete(key: 'api_key');
    await _storage.delete(key: 'login_response');
    await clearUserApiKey();
  }

  static const String _apiKeyKey = 'user_api_key';
  static const String _usernameKey = 'username';
  static const String _userEmailKey = 'user_email';

  // Save API key
  Future<void> saveUserApiKeyV2(String apiKey) async {
    try {
      await _storage.write(key: _apiKeyKey, value: apiKey);
      debugLog('✅ API Key saved to secure storage');
    } catch (e) {
      debugLog('❌ Error saving API key: $e');
      rethrow;
    }
  }

  // Get API key
  Future<String> getUserApiKeyV2() async {
    try {
      final apiKey = await _storage.read(key: _apiKeyKey);
      return apiKey ?? '';
    } catch (e) {
      debugLog('❌ Error reading API key: $e');
      return '';
    }
  }

  // Clear API key (for logout)
  Future<void> clearUserApiKey() async {
    try {
      await _storage.delete(key: _apiKeyKey);
      await _storage.delete(key: _usernameKey);
      await _storage.delete(key: _userEmailKey);
      debugLog('✅ User data cleared from secure storage');
    } catch (e) {
      debugLog('❌ Error clearing user data: $e');
      rethrow;
    }
  }

  // Optional: Save additional user info
  Future<void> saveUserInfo({
    required String username,
    required String email,
  }) async {
    try {
      await _storage.write(key: _usernameKey, value: username);
      await _storage.write(key: _userEmailKey, value: email);
      debugLog('✅ User info saved to secure storage');
    } catch (e) {
      debugLog('❌ Error saving user info: $e');
      rethrow;
    }
  }

  // Get username
  Future<String> getUsername() async {
    try {
      final username = await _storage.read(key: _usernameKey);
      return username ?? '';
    } catch (e) {
      debugLog('❌ Error reading username: $e');
      return '';
    }
  }

  // Get user email
  Future<String> getUserEmail() async {
    try {
      final email = await _storage.read(key: _userEmailKey);
      return email ?? '';
    } catch (e) {
      debugLog('❌ Error reading user email: $e');
      return '';
    }
  }

  // Check if user is logged in
  Future<bool> isUserLoggedIn() async {
    try {
      final apiKey = await getUserApiKeyV2();
      return apiKey.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}

final localStorageProvider = Provider<SecureStorage>((ref) => SecureStorage());
