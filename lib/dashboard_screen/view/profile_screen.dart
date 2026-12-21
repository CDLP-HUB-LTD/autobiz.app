import 'package:autobiz_app/core/widgets/top_snack_bar.dart';
import 'package:autobiz_app/login_screen/forgot_password/view/forgot_password_screen.dart';
import 'package:autobiz_app/login_screen/presentation/biometric_sign_in.dart';
import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _biometricEnabledProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(biometricSignInProvider).isEnabled(),
);

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _busy = false;

  Future<void> _setBiometrics(bool enabled) async {
    final login = ref.read(loginScreenNotifierProvider).loginScreenResponse;
    if (_busy || login == null) return;
    setState(() => _busy = true);
    try {
      final service = ref.read(biometricSignInProvider);
      if (enabled) {
        await service.enable(login);
      } else {
        await service.disable();
      }
      if (mounted) ref.invalidate(_biometricEnabledProvider);
    } catch (error) {
      if (!mounted) return;
      showTopSnackBar(
        context,
        SnackBar(
          content: Text(
            error is FormatException
                ? error.message
                : 'Could not change biometric sign-in. Please try again.',
          ),
        ),
        isSuccess: false,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = ref
        .watch(loginScreenNotifierProvider)
        .loginScreenResponse
        ?.data;
    final enabled = supportsBiometricSignIn
        ? ref.watch(_biometricEnabledProvider)
        : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    const CircleAvatar(
                      radius: 28,
                      child: Icon(Icons.person_outline),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      account?.fullname ?? 'Your account',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    if (account?.username?.isNotEmpty == true)
                      ListTile(
                        title: const Text('Username'),
                        subtitle: Text(account!.username!),
                      ),
                    if (account?.email?.isNotEmpty == true)
                      ListTile(
                        title: const Text('Email'),
                        subtitle: Text(account!.email!),
                      ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              if (account?.email?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.lock_outline),
                    title: const Text('Change Password'),
                    subtitle: const Text(
                      'Verify a code sent to your account email.',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ForgotPasswordScreen(
                          accountEmail: account!.email!.trim(),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              if (enabled != null) ...[
                const SizedBox(height: 16),
                Card(
                  child: SwitchListTile(
                    secondary: const Icon(Icons.fingerprint),
                    title: const Text('Biometric sign-in'),
                    subtitle: Text(
                      enabled.hasError
                          ? 'Could not read your device setting.'
                          : 'Use your enrolled fingerprint or face on this device.',
                    ),
                    value: enabled.valueOrNull ?? false,
                    onChanged: _busy || enabled.isLoading || account == null
                        ? null
                        : _setBiometrics,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
