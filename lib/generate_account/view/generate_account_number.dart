// ignore_for_file: deprecated_member_use, avoid_print

import 'package:autobiz_app/core/widgets/top_snack_bar.dart';
import 'package:autobiz_app/generate_account/presentation/model/generate_account_number_request.dart';
import 'package:autobiz_app/generate_account/presentation/notifier/generate_account_number_notifier.dart';
import 'package:flutter/material.dart';
import 'package:autobiz_app/generate_account/presentation/model/generate_account_number_response.dart';
import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_notifier.dart';
import 'package:flutter/services.dart';
import 'package:autobiz_app/const/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GenerateAccountNumber extends ConsumerStatefulWidget {
  const GenerateAccountNumber({super.key});

  @override
  ConsumerState<GenerateAccountNumber> createState() =>
      _GenerateAccountNumberState();
}

class _GenerateAccountNumberState extends ConsumerState<GenerateAccountNumber>
    with TickerProviderStateMixin {
  bool _isGenerating = false;
  final _code = TextEditingController();
  GenerateAccountNumberResponse? _challenge;
  List<AccountInfo> _accounts = const [];
  int _selected = 0;
  bool get _accountGenerated => _accounts.isNotEmpty;
  String get _generatedAccountNumber => _accounts[_selected].accountNumber;
  String get _bankName => _accounts[_selected].bankName;
  String get _customerName => _accounts[_selected].customerName;
  String? _errorMessage;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );
  }

  @override
  void dispose() {
    _code.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _generateAccountNumber() =>
      _submit(const GenerateAccountNumberRequest.generate());

  Future<void> _submit(GenerateAccountNumberRequest request) async {
    if (_isGenerating) return;
    setState(() {
      _isGenerating = true;
      _errorMessage = null;
    });
    final result = await ref
        .read(generateAccountNumberNotifierProvider.notifier)
        .submit(request);
    if (!mounted) return;
    _code.clear();
    if (result.status && !result.otpRequired && result.accounts.isNotEmpty) {
      await ref
          .read(loginScreenNotifierProvider.notifier)
          .updateWalletAccounts(
            result.accounts.map((account) => account.toJson()).toList(),
          );
      if (!mounted) return;
      setState(() {
        _challenge = null;
        _isGenerating = false;
        _accounts = result.accounts;
      });
      _animationController.forward();
      return;
    }
    setState(() {
      _isGenerating = false;
      if (!result.status) {
        _errorMessage =
            result.serverMessage ??
            'Unable to confirm your account. Please try again.';
      } else if (result.otpRequired && result.gateway.isNotEmpty) {
        _challenge = result;
      } else {
        _challenge = null;
        _errorMessage =
            'No bank account details were returned. Check your wallet or try again.';
      }
    });
  }

  void _verifyCode() {
    final challenge = _challenge!;
    if (challenge.expiresAt?.isBefore(DateTime.now()) == true) {
      setState(
        () => _errorMessage = 'This code has expired. Request a new code.',
      );
      return;
    }
    if (_code.text.length < 4) {
      setState(() => _errorMessage = 'Enter the 4 to 8 digit code.');
      return;
    }
    _submit(
      GenerateAccountNumberRequest.verify(
        gateway: challenge.gateway,
        otp: _code.text,
      ),
    );
  }

  Widget _verificationScreen(GenerateAccountNumberResponse challenge) {
    final expiry = challenge.expiresAt;
    return Scaffold(
      appBar: AppBar(title: const Text('Verify bank account')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              challenge.serverMessage ?? 'Enter the code sent by your bank.',
            ),
            if (challenge.accountsGenerated)
              const Text(
                'Some accounts are already available. This code is for the remaining account.',
              ),
            if (expiry != null)
              Text(
                'Code expires at ${TimeOfDay.fromDateTime(expiry).format(context)}',
              ),
            const SizedBox(height: 20),
            TextField(
              controller: _code,
              enabled: !_isGenerating,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
              decoration: const InputDecoration(
                labelText: 'Verification code',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _verifyCode(),
            ),
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _isGenerating ? null : _verifyCode,
              child: Text(_isGenerating ? 'Please wait…' : 'Verify code'),
            ),
            TextButton(
              onPressed: _isGenerating ? null : _generateAccountNumber,
              child: const Text('Request a new code'),
            ),
          ],
        ),
      ),
    );
  }

  void _copyAccountNumber() async {
    await Clipboard.setData(ClipboardData(text: _generatedAccountNumber));
    if (mounted) {
      showTopSnackBar(
        context,
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              const Text('Account number copied to clipboard!'),
            ],
          ),
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        isSuccess: true,
      );
    }
  }

  void _proceedToDashboard() {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil('/dashboard', (route) => false);
  }

  void _retryGeneration() {
    setState(() {
      _errorMessage = null;
    });
    _generateAccountNumber();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(generateAccountNumberNotifierProvider);
    if (_challenge != null) return _verificationScreen(_challenge!);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Add top padding for back button
                  const SizedBox(height: 50),

                  // Header Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.secondary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(40),
                          ),
                          child: const Icon(
                            Icons.account_balance,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Generate Account Number',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Your KYC has been verified successfully. Generate your account number to start using AutoBiz services.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Generation Status Section
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        if (!_accountGenerated &&
                            !_isGenerating &&
                            _errorMessage == null) ...[
                          // Initial state
                          Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 64,
                            color: AppColors.primary.withOpacity(0.7),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Ready to Generate',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Click the button below to generate your unique account number',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ] else if (_isGenerating) ...[
                          // Loading state
                          SizedBox(
                            width: 64,
                            height: 64,
                            child: CircularProgressIndicator(
                              strokeWidth: 4,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Generating Account...',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Please wait while we create your account number',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ] else if (_errorMessage != null) ...[
                          // Error state
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.error.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(40),
                            ),
                            child: Icon(
                              Icons.error_outline,
                              size: 40,
                              color: AppColors.error,
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Generation Failed',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _errorMessage!,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ] else if (_accountGenerated) ...[
                          // Success state with animation
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: SlideTransition(
                              position: _slideAnimation,
                              child: Column(
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                    child: Icon(
                                      Icons.check_circle,
                                      size: 40,
                                      color: AppColors.success,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  const Text(
                                    'Account Generated!',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  if (_accounts.length > 1)
                                    DropdownButton<int>(
                                      isExpanded: true,
                                      value: _selected,
                                      items: [
                                        for (final (index, account)
                                            in _accounts.indexed)
                                          DropdownMenuItem(
                                            value: index,
                                            child: Text(
                                              '${account.bankName} · ${account.accountNumber}',
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                      ],
                                      onChanged: (index) {
                                        if (index != null) {
                                          setState(() => _selected = index);
                                        }
                                      },
                                    ),
                                  // Account Details Card
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.primary.withOpacity(0.05),
                                          AppColors.secondary.withOpacity(0.05),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.primary.withOpacity(
                                          0.2,
                                        ),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Account Details',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 16),

                                        // Bank Name
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.account_balance,
                                              size: 20,
                                              color: AppColors.textSecondary,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Text(
                                                    'Bank Name',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                  Text(
                                                    _bankName,
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          AppColors.textPrimary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),

                                        // Account Number
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.credit_card,
                                              size: 20,
                                              color: AppColors.textSecondary,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Text(
                                                    'Account Number',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                  Row(
                                                    children: [
                                                      Text(
                                                        _generatedAccountNumber,
                                                        style: const TextStyle(
                                                          fontSize: 18,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: AppColors
                                                              .textPrimary,
                                                          fontFamily:
                                                              'monospace',
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      GestureDetector(
                                                        onTap:
                                                            _copyAccountNumber,
                                                        child: Container(
                                                          padding:
                                                              const EdgeInsets.all(
                                                                4,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color: AppColors
                                                                .primary
                                                                .withOpacity(
                                                                  0.1,
                                                                ),
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  4,
                                                                ),
                                                          ),
                                                          child: Icon(
                                                            Icons.copy,
                                                            size: 16,
                                                            color: AppColors
                                                                .primary,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),

                                        // Account Holder
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.person,
                                              size: 20,
                                              color: AppColors.textSecondary,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Text(
                                                    'Account Holder',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                  Text(
                                                    _customerName,
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          AppColors.textPrimary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 32),

                        // Action Buttons
                        if (!_accountGenerated &&
                            !_isGenerating &&
                            _errorMessage == null) ...[
                          // Generate Button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.secondary,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ElevatedButton(
                                onPressed: _generateAccountNumber,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Generate Account Number',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ] else if (_errorMessage != null) ...[
                          // Retry Button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.secondary,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ElevatedButton(
                                onPressed: _retryGeneration,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Try Again',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ] else if (_accountGenerated) ...[
                          // Success Buttons
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: Column(
                              children: [
                                // Copy Button
                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: OutlinedButton.icon(
                                    onPressed: _copyAccountNumber,
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(
                                        color: AppColors.primary,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    icon: Icon(
                                      Icons.copy,
                                      color: AppColors.primary,
                                    ),
                                    label: Text(
                                      'Copy Account Number',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Continue Button
                                SizedBox(
                                  width: double.infinity,
                                  height: 56,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.primary,
                                          AppColors.secondary,
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: ElevatedButton(
                                      onPressed: _proceedToDashboard,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                      child: const Text(
                                        'Continue to Dashboard',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Info Section
                  if (_accountGenerated)
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.success.withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: AppColors.success,
                              size: 24,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Important Information',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    '• Keep your account number safe and secure\n• You can now receive payments and manage your hosting services\n• Your account is ready for transactions',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textSecondary,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Back Button positioned in upper left (only show if not generating)
            if (!_isGenerating)
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.arrow_back,
                      color: AppColors.textPrimary,
                      size: 24,
                    ),
                    tooltip: 'Back',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
