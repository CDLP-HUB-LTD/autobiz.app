// ignore_for_file: deprecated_member_use

import 'package:autobiz_app/core/widgets/top_snack_bar.dart';
import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_request.dart';
import 'package:autobiz_app/login_screen/presentation/biometric_sign_in.dart';
import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_notifier.dart';
import 'package:autobiz_app/login_screen/forgot_password/view/forgot_password_screen.dart';
import 'package:autobiz_app/login_screen/registration_screen/view/registration_screen.dart';
import 'package:autobiz_app/services/notification_service.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _biometricLoading = false;

  Future<void> _handleBiometricSignIn() async {
    if (_biometricLoading) return;
    setState(() => _biometricLoading = true);
    try {
      final login = await ref.read(biometricSignInProvider).signIn();
      if (!mounted || login == null) return;
      await ref
          .read(loginScreenNotifierProvider.notifier)
          .restoreSession(login);
      if (mounted) Navigator.pushReplacementNamed(context, '/dashboard');
    } catch (error) {
      if (!mounted) return;
      showTopSnackBar(
        context,
        SnackBar(
          content: Text(
            error is FormatException
                ? error.message
                : 'Biometric sign-in could not be completed. Try signing in with your password.',
          ),
        ),
        isSuccess: false,
      );
    } finally {
      if (mounted) setState(() => _biometricLoading = false);
    }
  }

  String? _validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your username';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    return null;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    String? deviceId = await NotificationService()
        .getToken(); // Still the FCM token

    final request = LoginScreenRequest(
      process: "au_mobile_auth",
      cmd: "autobiz_login",
      username: _usernameController.text.trim(),
      password: _passwordController.text,
      deviceId: deviceId,
    );

    try {
      await ref
          .read(loginScreenNotifierProvider.notifier)
          .loginScreen(
            onSuccess: (message) {
              if (mounted) {
                showTopSnackBar(
                  context,
                  SnackBar(
                    content: Text(
                      message,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  isSuccess: true,
                );
                Navigator.pushReplacementNamed(context, '/dashboard');
              }
            },
            data: request,
            onError: (error) {
              if (mounted) {
                String errorMessage = _getErrorMessage(error);

                showTopSnackBar(
                  context,
                  SnackBar(
                    content: Text(
                      errorMessage,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  isSuccess: false,
                );
              }
            },
          );
    } catch (error) {
      if (mounted) {
        showTopSnackBar(
          context,
          SnackBar(
            content: Text(
              _getErrorMessage(error.toString()),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          isSuccess: false,
        );
      }
    }
  }

  void _navigateToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegistrationScreen()),
    );
  }

  void _navigateToForgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
    );
  }

  String _getErrorMessage(String error) {
    if (error.toLowerCase().contains('login attempt failed') ||
        error.toLowerCase().contains('username and password') ||
        error.toLowerCase().contains('incorrect')) {
      return 'Incorrect username or password. Please try again.';
    } else if (error.toLowerCase().contains('network') ||
        error.toLowerCase().contains('connection')) {
      return 'Network error. Please check your internet connection.';
    } else if (error.toLowerCase().contains('server')) {
      return 'Server error. Please try again later.';
    } else {
      return error.isNotEmpty ? error : 'An unexpected error occurred.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginScreenNotifierProvider);
    final loading =
        state.loginScreenState == LoadState.loading || _biometricLoading;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 820;
            final panel = _SignInBrand(expanded: wide);
            final form = Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: EdgeInsets.all(wide ? 36 : 24),
                child: AutofillGroup(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Welcome back', style: text.headlineSmall),
                        const SizedBox(height: 6),
                        const Text(
                          'Sign in to manage your website services.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 28),
                        TextFormField(
                          controller: _usernameController,
                          enabled: !loading,
                          validator: _validateUsername,
                          autofillHints: const [AutofillHints.username],
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Username',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          enabled: !loading,
                          obscureText: _obscurePassword,
                          validator: _validatePassword,
                          autofillHints: const [AutofillHints.password],
                          onFieldSubmitted: loading
                              ? null
                              : (_) => _handleLogin(),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              tooltip: _obscurePassword
                                  ? 'Show password'
                                  : 'Hide password',
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: loading
                                ? null
                                : _navigateToForgotPassword,
                            child: const Text('Forgot Password?'),
                          ),
                        ),
                        if (state.loginScreenState == LoadState.error)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              _getErrorMessage(state.errorMessage ?? ''),
                              style: const TextStyle(color: AppColors.error),
                            ),
                          ),
                        FilledButton(
                          onPressed: loading ? null : _handleLogin,
                          child: loading
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Sign In'),
                        ),
                        if (supportsBiometricSignIn) ...[
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: loading ? null : _handleBiometricSignIn,
                            icon: const Icon(Icons.fingerprint),
                            label: const Text('Sign in with biometrics'),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text("Don't have an account?"),
                            TextButton(
                              onPressed: loading ? null : _navigateToRegister,
                              child: const Text('Register'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 3,
                          decoration: BoxDecoration(
                            gradient: AppColors.brandGradient,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 40)
                      .clamp(0.0, double.infinity)
                      .toDouble(),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: wide ? 1020 : 480),
                    child: wide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(child: panel),
                              const SizedBox(width: 24),
                              Expanded(child: form),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [panel, const SizedBox(height: 16), form],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SignInBrand extends StatelessWidget {
  const _SignInBrand({required this.expanded});

  final bool expanded;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: expanded ? 474 : 0),
    padding: EdgeInsets.all(expanded ? 36 : 24),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: AppColors.brandWash,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Image.asset(
              'assets/images/brand_mark.png',
              width: 44,
              height: 41,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
            const SizedBox(width: 12),
            const Text(
              'AutoBiz',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 26,
                letterSpacing: -1,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        if (expanded) ...[
          const SizedBox(height: 42),
          const Text(
            'Your AutoBiz workspace',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 38,
              height: 1.08,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Manage your sites, browse the Marketplace, and track wallet activity.',
            style: TextStyle(
              color: AppColors.secondary,
              fontSize: 16,
              height: 1.4,
            ),
          ),
        ],
      ],
    ),
  );
}
