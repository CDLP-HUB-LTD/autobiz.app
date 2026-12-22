import 'package:autobiz_app/core/widgets/top_snack_bar.dart';
import 'package:autobiz_app/login_screen/forgot_password/view/forgot_password_screen.dart';
import 'package:autobiz_app/login_screen/presentation/biometric_sign_in.dart';
import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../presentation/member_profile.dart';
import 'profile_editor.dart';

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

  Future<void> _edit(MemberProfile profile, ProfileField field) async {
    if (_busy) return;
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ProfileEditor(profile: profile, field: field),
    );
    if (!mounted || saved != true) return;
    setState(() => _busy = true);
    try {
      ref.invalidate(memberProfileProvider);
      await ref.read(memberProfileProvider.future);
      if (mounted) {
        showTopSnackBar(
          context,
          const SnackBar(content: Text('Profile updated.')),
          isSuccess: true,
        );
      }
    } catch (_) {
      if (mounted) {
        showTopSnackBar(
          context,
          const SnackBar(
            content: Text('Saved. Refresh to load the latest details.'),
          ),
          isSuccess: false,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
    if (account?.apiKey?.isNotEmpty == true &&
        account?.restrictedPushOnly == false) {
      ref.listen(memberProfileProvider, (_, next) {
        if (next case AsyncData(:final value)) {
          if (value.name != account?.fullname ||
              value.email != account?.email) {
            ref
                .read(loginScreenNotifierProvider.notifier)
                .updateProfile(value.name, value.email);
          }
        }
      });
    }
    final result =
        account?.apiKey?.isNotEmpty == true &&
            account?.restrictedPushOnly == false
        ? ref.watch(memberProfileProvider)
        : null;
    final profile = result?.valueOrNull;
    final name = profile?.name;
    final email = profile?.email ?? account?.email ?? '';
    final editable =
        profile != null &&
        !_busy &&
        result?.isLoading != true &&
        result?.hasError != true;
    final enabled = supportsBiometricSignIn
        ? ref.watch(_biometricEnabledProvider)
        : null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          if (result != null)
            IconButton(
              tooltip: 'Refresh Profile',
              onPressed: _busy
                  ? null
                  : () => ref.invalidate(memberProfileProvider),
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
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
                      name?.isNotEmpty == true
                          ? name!
                          : account?.fullname ?? 'Your account',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    if (account?.username?.isNotEmpty == true)
                      ListTile(
                        title: const Text('Username'),
                        subtitle: Text(account!.username!),
                      ),
                    if (result?.isLoading == true)
                      const LinearProgressIndicator(),
                    if (result?.hasError == true)
                      TextButton(
                        onPressed: () => ref.invalidate(memberProfileProvider),
                        child: const Text(
                          'Could not load profile. Tap to retry.',
                        ),
                      ),
                    if (profile != null)
                      ListTile(
                        title: const Text('Edit Name'),
                        leading: const Icon(Icons.edit_outlined),
                        onTap: editable
                            ? () => _edit(profile, ProfileField.name)
                            : null,
                      ),
                    if (email.isNotEmpty || profile != null)
                      ListTile(
                        title: const Text('Email'),
                        subtitle: Text(email.isEmpty ? 'Not set' : email),
                      ),
                    if (profile != null)
                      for (final field in ProfileField.values.skip(1))
                        if (profile.editable ||
                            field.key != null &&
                                profile.values[field.key]!.isNotEmpty)
                          ListTile(
                            title: Text(field.title),
                            subtitle: field.key == null
                                ? null
                                : Text(
                                    profile.values[field.key]!.isEmpty
                                        ? 'Not set'
                                        : profile.values[field.key]!,
                                  ),
                            trailing: profile.editable
                                ? const Icon(Icons.edit_outlined)
                                : null,
                            onTap: editable && profile.editable
                                ? () => _edit(profile, field)
                                : null,
                          ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              if (email.isNotEmpty) ...[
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
                        builder: (_) =>
                            ForgotPasswordScreen(accountEmail: email.trim()),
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
