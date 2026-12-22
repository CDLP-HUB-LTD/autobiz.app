import 'package:autobiz_app/const/app_colors.dart';
import 'package:intl/intl.dart';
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
    final fullName = name?.trim().isNotEmpty == true
        ? name!.trim()
        : account?.fullname?.trim() ?? '';
    final username = account?.username?.trim() ?? '';
    final initials = fullName
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word.characters.first)
        .join()
        .toUpperCase();

    Widget info(
      String label,
      IconData icon, {
      String? value,
      VoidCallback? onTap,
    }) => ListTile(
      leading: Icon(icon, color: AppColors.link, size: 21),
      title: Text(label),
      subtitle: value == null ? null : Text(value.isEmpty ? 'Not set' : value),
      trailing: onTap == null
          ? null
          : const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
    );

    List<Widget> field(ProfileField item, IconData icon) {
      if (profile == null) return [];
      var value = profile.values[item.key];
      if (!profile.editable && (value == null || value.isEmpty)) return [];
      if (item == ProfileField.dob && value != null) {
        final date = DateTime.tryParse(value);
        if (date != null) value = DateFormat('d MMM y').format(date);
      }
      return [
        info(
          item.title,
          icon,
          value: value,
          onTap: editable && profile.editable
              ? () => _edit(profile, item)
              : null,
        ),
      ];
    }

    Widget section(String title, List<Widget> rows) {
      if (rows.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: ListTileTheme(
                data: const ListTileThemeData(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 3,
                  ),
                  horizontalTitleGap: 12,
                  minLeadingWidth: 22,
                  titleTextStyle: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                  subtitleTextStyle: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.textSecondary,
                  ),
                ),
                child: Column(
                  children: [
                    for (final row in rows) ...[
                      if (row != rows.first)
                        const Divider(
                          height: 1,
                          indent: 50,
                          endIndent: 16,
                          color: AppColors.border,
                        ),
                      row,
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    final verification = <String>[
      for (final entry in {
        'BVN': account?.kyc?.isBvnVerified,
        'NIN': account?.kyc?.isNinVerified,
      }.entries)
        if (entry.value == 'yes' || entry.value == 'no')
          '${entry.key} · ${entry.value == 'yes' ? 'Verified' : 'Not verified'}',
    ];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          if (result != null)
            IconButton(
              tooltip: 'Refresh Profile',
              onPressed: _busy || result.isLoading
                  ? null
                  : () => ref.invalidate(memberProfileProvider),
              icon: const Icon(Icons.refresh_rounded),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.brandWash,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.ink,
                          foregroundColor: Colors.white,
                          child: initials.isEmpty
                              ? const Icon(Icons.person_outline_rounded)
                              : ExcludeSemantics(
                                  child: Text(
                                    initials,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fullName.isEmpty ? 'Your account' : fullName,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              if (username.isNotEmpty)
                                Text(
                                  username,
                                  semanticsLabel: 'Username, $username',
                                  style: const TextStyle(
                                    color: AppColors.secondary,
                                    fontSize: 14,
                                  ),
                                ),
                              if (profile != null)
                                TextButton.icon(
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    foregroundColor: AppColors.link,
                                  ),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Edit Name'),
                                  onPressed: editable
                                      ? () => _edit(profile, ProfileField.name)
                                      : null,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
                  section('Personal details', [
                    if (email.isNotEmpty || profile != null)
                      info('Email', Icons.mail_outline_rounded, value: email),
                    ...field(ProfileField.phone, Icons.phone_outlined),
                    ...field(ProfileField.dob, Icons.cake_outlined),
                  ]),
                  section('Address', [
                    ...field(ProfileField.street, Icons.home_outlined),
                    ...field(ProfileField.location, Icons.location_on_outlined),
                  ]),
                  section('Security', [
                    if (verification.isNotEmpty)
                      info(
                        'Identity verification',
                        Icons.verified_user_outlined,
                        value: verification.join('\n'),
                      ),
                    if (email.isNotEmpty)
                      info(
                        'Change Password',
                        Icons.lock_outline_rounded,
                        value: 'Verify a code sent to your account email.',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ForgotPasswordScreen(
                              accountEmail: email.trim(),
                            ),
                          ),
                        ),
                      ),
                    ...field(ProfileField.security, Icons.shield_outlined),
                    if (enabled != null)
                      SwitchListTile(
                        secondary: const Icon(
                          Icons.fingerprint,
                          color: AppColors.link,
                        ),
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
                  ]),
                  section('About you', [
                    ...field(ProfileField.survey, Icons.campaign_outlined),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
