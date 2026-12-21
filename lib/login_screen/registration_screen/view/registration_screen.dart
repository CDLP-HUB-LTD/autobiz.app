// ignore_for_file: deprecated_member_use, avoid_print

import 'package:autobiz_app/core/widgets/top_snack_bar.dart';
import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/login_screen/otp_screen/view/otp_screen.dart';
import 'package:autobiz_app/login_screen/registration_screen/presentation/model/registration_screen_request.dart';
import 'package:autobiz_app/login_screen/registration_screen/presentation/notiifier/registration_screen_notifier.dart';
import 'package:autobiz_app/login_screen/registration_screen/presentation/notiifier/website_data_notifier.dart';
import 'package:autobiz_app/login_screen/view/login_screen.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({super.key});

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _referralCodeController = TextEditingController();
  final _countryController = TextEditingController(text: "160");

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Add these for field-specific error handling
  String? _emailError;
  String? _phoneError;
  String? _usernameError;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _referralCodeController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(websiteDataNotifierProvider.notifier).websiteData();
    });
  }

  // Clear field-specific errors when user starts typing
  void _clearFieldErrors() {
    if (mounted) {
      setState(() {
        _emailError = null;
        _phoneError = null;
        _usernameError = null;
      });
    }
  }

  // Enhanced validation methods
  String? _validateFirstName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your first name';
    }
    if (value.trim().length < 2) {
      return 'First name must be at least 2 characters';
    }
    // Remove special characters that might cause API issues
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
      return 'First name can only contain letters and spaces';
    }
    return null;
  }

  String? _validateLastName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your last name';
    }
    if (value.trim().length < 2) {
      return 'Last name must be at least 2 characters';
    }
    // Remove special characters that might cause API issues
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
      return 'Last name can only contain letters and spaces';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (_emailError != null) return _emailError;
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email address';
    }
    // Enhanced email validation to match API expectations
    final emailRegex = RegExp(
      r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$",
    );
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  // Updated validation method - makes phone truly optional
  String? _validatePhone(String? value) {
    if (_phoneError != null) return _phoneError;

    // Allow empty phone number since it's optional
    if (value == null || value.trim().isEmpty) {
      return null; // No error if empty
    }

    // Only validate format if user enters something
    String cleanPhone = value.replaceAll(RegExp(r'[^\d]'), '');

    // Validate phone number length only if provided
    if (cleanPhone.length < 10 || cleanPhone.length > 15) {
      return 'Please enter a valid phone number (10-15 digits)';
    }
    return null;
  }
  // String? _validatePhone(String? value) {
  //   if (_phoneError != null) return _phoneError;
  //   if (value == null || value.trim().isEmpty) {
  //     return 'Please enter your phone number';
  //   }
  //   // Clean phone number - remove all non-digits
  //   String cleanPhone = value.replaceAll(RegExp(r'[^\d]'), '');

  //   // Validate phone number length (should be 10-15 digits as per your API)
  //   if (cleanPhone.length < 10 || cleanPhone.length > 15) {
  //     return 'Please enter a valid phone number (10-15 digits)';
  //   }
  //   return null;
  // }

  String? _validateUsername(String? value) {
    if (_usernameError != null) return _usernameError;
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a username';
    }
    if (value.trim().length < 3) {
      return 'Username must be at least 3 characters';
    }
    if (value.trim().length > 20) {
      return 'Username cannot exceed 20 characters';
    }
    // Enhanced username validation
    final usernameRegex = RegExp(r'^[a-zA-Z0-9_]+$');
    if (!usernameRegex.hasMatch(value.trim())) {
      return 'Username can only contain letters, numbers, and underscores';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (value.length > 50) {
      return 'Password cannot exceed 50 characters';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  // Check if email verification is allowed from website data
  bool _isEmailVerificationAllowed() {
    final websiteDataState = ref.read(websiteDataNotifierProvider);

    if (websiteDataState
            .websiteDataResponse
            ?.getWebsiteData
            ?.allowEmailVerification ==
        null) {
      return false;
    }

    final emailVerificationEnabled =
        websiteDataState
            .websiteDataResponse
            ?.getWebsiteData
            ?.allowEmailVerification ==
        '1';
    final otpRegEnabled =
        websiteDataState.websiteDataResponse?.getWebsiteData?.allowOtpReg ==
        '1';

    return emailVerificationEnabled || otpRegEnabled;
  }

  void _showSuccessSnackBar(String message) {
    if (!mounted) return;

    HapticFeedback.lightImpact();
    showTopSnackBar(
      context,
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 4),
      ),
      isSuccess: true,
    );
  }

  void _showErrorSnackBar(String error, {Map<String, dynamic>? errorData}) {
    if (!mounted) return;

    if (errorData != null) {
      setState(() {
        _emailError = errorData['email'];
        _phoneError = errorData['phone'];
        _usernameError = errorData['username'];
      });
      _formKey.currentState?.validate();
    }

    HapticFeedback.mediumImpact();
    showTopSnackBar(
      context,
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(error, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 5),
      ),
      isSuccess: false,
    );
  }

  void _showInfoSnackBar(String message) {
    if (!mounted) return;

    showTopSnackBar(
      context,
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 4),
      ),
      isSuccess: true,
    );
  }

  void _parseFieldErrors(String errorMessage) {
    setState(() {
      // Reset previous errors
      _emailError = null;
      _phoneError = null;
      _usernameError = null;

      // Check for specific field errors in the message
      if (errorMessage.toLowerCase().contains('email') &&
          (errorMessage.toLowerCase().contains('already') ||
              errorMessage.toLowerCase().contains('taken') ||
              errorMessage.toLowerCase().contains('registered'))) {
        _emailError = 'This email is already registered';
      }

      if (errorMessage.toLowerCase().contains('phone') &&
          (errorMessage.toLowerCase().contains('already') ||
              errorMessage.toLowerCase().contains('taken') ||
              errorMessage.toLowerCase().contains('registered'))) {
        _phoneError = 'This phone number is already registered';
      }

      if (errorMessage.toLowerCase().contains('username') &&
          (errorMessage.toLowerCase().contains('already') ||
              errorMessage.toLowerCase().contains('taken') ||
              errorMessage.toLowerCase().contains('registered'))) {
        _usernameError = 'This username is already taken';
      }
    });

    // Trigger form validation to show errors under fields
    _formKey.currentState?.validate();
  }

  void _handleRegistration() async {
    // Clear previous field errors
    _clearFieldErrors();

    if (!_formKey.currentState!.validate()) return;

    final websiteDataState = ref.read(websiteDataNotifierProvider);
    if (websiteDataState.websiteDataResponse?.getWebsiteData == null) {
      _showErrorSnackBar('Loading website configuration. Please try again.');
      return;
    }

    // Clean phone number for API - send empty string if not provided
    String cleanPhone = _phoneController.text.trim().isEmpty
        ? ""
        : _phoneController.text.replaceAll(RegExp(r'[^\d]'), '');

    print('📞 Phone value being sent: "$cleanPhone"');

    // Create request object with exact field names as shown in Postman
    final request = RegistrationScreenRequest(
      process: "au_mobile_auth",
      cmd: "autobiz_register",
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      passConfirmation: _passwordController.text,
      //phone: cleanPhone, // Will be empty string if not provided
      country: "160",
      refBy: _referralCodeController.text
          .trim(), // No need to check isEmpty now
      authType: "otp",
    );

    //print('📤 Request phone field: "${request.phone}"');

    try {
      await ref
          .read(registrationScreenNotifierProvider.notifier)
          .registrationScreen(
            data: request,
            onSuccess: (success) {
              _showSuccessSnackBar(success);

              // Check multiple indicators that suggest OTP was sent
              bool emailSentByAPI =
                  success.toLowerCase().contains('email has been sent') ||
                  success.toLowerCase().contains('check your mail') ||
                  success.toLowerCase().contains('mailbox') ||
                  success.toLowerCase().contains('verification') ||
                  success.toLowerCase().contains('otp') ||
                  success.toLowerCase().contains('code sent');

              // Check email verification setting from website data
              final isEmailVerificationRequired = _isEmailVerificationAllowed();

              print(
                'Email verification required: $isEmailVerificationRequired',
              );
              print('Email sent by API: $emailSentByAPI');

              // Navigate to OTP if verification is required or API indicates email was sent
              bool shouldNavigateToOTP =
                  isEmailVerificationRequired || emailSentByAPI;

              if (shouldNavigateToOTP) {
                // Navigate to OTP screen
                Future.delayed(const Duration(milliseconds: 1500), () {
                  if (mounted) {
                    _showInfoSnackBar(
                      'Please check your email (including spam folder) for the verification code.',
                    );

                    // Navigate to OTP screen after showing info
                    Future.delayed(const Duration(milliseconds: 2000), () {
                      if (mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => OTPVerificationScreen(
                              email: _emailController.text.trim(),
                              userData: {
                                'firstName': _firstNameController.text.trim(),
                                'lastName': _lastNameController.text.trim(),
                                'email': _emailController.text.trim(),
                                'phone': cleanPhone,
                                'username': _usernameController.text.trim(),
                                'password': _passwordController.text,
                                'referralCode': _referralCodeController.text
                                    .trim(),
                                'country': "160",
                              },
                              fromForgotPassword: false,
                            ),
                          ),
                        );
                      }
                    });
                  }
                });
              } else {
                // Navigate to login screen
                Future.delayed(const Duration(milliseconds: 1500), () {
                  if (mounted) {
                    _showInfoSnackBar(
                      'Account created successfully! You can now login.',
                    );

                    Future.delayed(const Duration(milliseconds: 1500), () {
                      if (mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                        );
                      }
                    });
                  }
                });
              }
            },
            onError: (error) {
              print('Registration Error: $error');
              _parseFieldErrors(error);
              _showErrorSnackBar(error);
            },
          );
    } catch (e) {
      print('Registration Exception: ${e.toString()}');
      _showErrorSnackBar('Registration failed: ${e.toString()}');
    }
  }

  void _navigateToLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
    List<TextInputFormatter>? inputFormatters,
    bool enabled = true,
    bool isOptional = false,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontSize = screenWidth * 0.04;

    return Container(
      margin: EdgeInsets.only(
        bottom: MediaQuery.of(context).size.height * 0.02,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              if (isOptional)
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.textSecondary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Optional',
                    style: TextStyle(
                      fontSize: fontSize * 0.8,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              obscureText: obscureText,
              validator: validator,
              enabled: enabled,
              inputFormatters: inputFormatters,
              onChanged: (value) {
                // Clear field-specific errors when user starts typing
                if ((controller == _emailController && _emailError != null) ||
                    (controller == _phoneController && _phoneError != null) ||
                    (controller == _usernameController &&
                        _usernameError != null)) {
                  _clearFieldErrors();
                }
              },
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Enter ${label.toLowerCase()}',
                hintStyle: TextStyle(
                  fontSize: fontSize,
                  color: AppColors.textSecondary.withOpacity(0.6),
                ),
                suffixIcon: suffixIcon,
                errorStyle: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w500,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red, width: 2),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red, width: 2),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                  vertical: MediaQuery.of(context).size.height * 0.02,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final websiteDataState = ref.watch(websiteDataNotifierProvider);
    final registrationState = ref.watch(registrationScreenNotifierProvider);

    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    final isSmallScreen = screenWidth < 360;
    final horizontalPadding = screenWidth * (isSmallScreen ? 0.05 : 0.06);
    final fontSize = screenWidth * (isSmallScreen ? 0.035 : 0.04);
    final buttonHeight = screenHeight * 0.07;

    final isLoading = registrationState.registrationScreenState.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: screenHeight * 0.02,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Welcome Section
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.03),
                  child: Column(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.secondary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.person_add,
                          color: Colors.white,
                          size: 35,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      Text(
                        'Join AutoBiz',
                        style: TextStyle(
                          fontSize: screenWidth * 0.06,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Create your account to get started',
                        style: TextStyle(
                          fontSize: fontSize,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                // Form Container
                websiteDataState.websiteDataResponse?.getWebsiteData == null
                    ? websiteDataState.websiteDataState == LoadState.error
                          ? Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(screenWidth * 0.05),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 15,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.cloud_off_outlined,
                                    size: 42,
                                    color: Colors.redAccent,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    websiteDataState.errorMessage?.isNotEmpty ==
                                            true
                                        ? websiteDataState.errorMessage!
                                        : 'Could not load website configuration.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: fontSize,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: () => ref
                                        .read(
                                          websiteDataNotifierProvider.notifier,
                                        )
                                        .websiteData(),
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Try again'),
                                  ),
                                ],
                              ),
                            )
                          : Container(
                              padding: EdgeInsets.all(screenWidth * 0.05),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 15,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  const CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    'Loading website configuration...',
                                    style: TextStyle(
                                      fontSize: fontSize,
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            )
                    : Container(
                        padding: EdgeInsets.all(screenWidth * 0.05),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Name Fields Row
                            Row(
                              children: [
                                Expanded(
                                  child: _buildInputField(
                                    label: 'First Name',
                                    controller: _firstNameController,
                                    validator: _validateFirstName,
                                    keyboardType: TextInputType.name,
                                    enabled: !isLoading,
                                  ),
                                ),
                                SizedBox(width: screenWidth * 0.04),
                                Expanded(
                                  child: _buildInputField(
                                    label: 'Last Name',
                                    controller: _lastNameController,
                                    validator: _validateLastName,
                                    keyboardType: TextInputType.name,
                                    enabled: !isLoading,
                                  ),
                                ),
                              ],
                            ),

                            // Other Fields
                            _buildInputField(
                              label: 'Email Address',
                              controller: _emailController,
                              validator: _validateEmail,
                              keyboardType: TextInputType.emailAddress,
                              enabled: !isLoading,
                            ),

                            _buildInputField(
                              label: 'Phone Number',
                              controller: _phoneController,
                              validator: _validatePhone,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              enabled: !isLoading,
                              isOptional:
                                  true, // This shows the "Optional" badge
                            ),

                            _buildInputField(
                              label: 'Username',
                              controller: _usernameController,
                              validator: _validateUsername,
                              keyboardType: TextInputType.text,
                              enabled: !isLoading,
                            ),

                            _buildInputField(
                              label: 'Password',
                              controller: _passwordController,
                              validator: _validatePassword,
                              obscureText: _obscurePassword,
                              enabled: !isLoading,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: AppColors.primary,
                                ),
                                onPressed: () {
                                  setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  );
                                },
                              ),
                            ),

                            _buildInputField(
                              label: 'Confirm Password',
                              controller: _confirmPasswordController,
                              validator: _validateConfirmPassword,
                              obscureText: _obscureConfirmPassword,
                              enabled: !isLoading,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirmPassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: AppColors.primary,
                                ),
                                onPressed: () {
                                  setState(
                                    () => _obscureConfirmPassword =
                                        !_obscureConfirmPassword,
                                  );
                                },
                              ),
                            ),

                            _buildInputField(
                              label: 'Referral Code',
                              controller: _referralCodeController,
                              validator: (value) => null,
                              keyboardType: TextInputType.text,
                              enabled: !isLoading,
                              isOptional: true,
                            ),

                            // Create Account Button
                            Container(
                              width: double.infinity,
                              height: buttonHeight,
                              margin: EdgeInsets.only(top: screenHeight * 0.01),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.secondary,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.4),
                                    blurRadius: 12,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: isLoading
                                    ? null
                                    : _handleRegistration,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: isLoading
                                    ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    Colors.white,
                                                  ),
                                              strokeWidth: 2,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            'Creating Account...',
                                            style: TextStyle(
                                              fontSize: fontSize,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Text(
                                        'Create Account',
                                        style: TextStyle(
                                          fontSize: fontSize,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),

                // Email verification status indicator
                if (websiteDataState.websiteDataResponse?.getWebsiteData !=
                    null)
                  Container(
                    margin: EdgeInsets.symmetric(vertical: screenHeight * 0.01),
                    padding: EdgeInsets.all(screenWidth * 0.03),
                    decoration: BoxDecoration(
                      color: _isEmailVerificationAllowed()
                          ? Colors.green.withOpacity(0.1)
                          : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _isEmailVerificationAllowed()
                            ? Colors.green.withOpacity(0.3)
                            : Colors.orange.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isEmailVerificationAllowed()
                              ? Icons.verified_user
                              : Icons.info_outline,
                          color: _isEmailVerificationAllowed()
                              ? Colors.green
                              : Colors.orange,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _isEmailVerificationAllowed()
                                ? 'Email verification is required after registration'
                                : 'You can login immediately after registration',
                            style: TextStyle(
                              fontSize: fontSize * 0.85,
                              color: _isEmailVerificationAllowed()
                                  ? Colors.green.shade700
                                  : Colors.orange.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Login Navigation Section
                Container(
                  margin: EdgeInsets.symmetric(vertical: screenHeight * 0.03),
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: AppColors.border.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: TextStyle(
                          fontSize: fontSize * 0.9,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      GestureDetector(
                        onTap: isLoading ? null : _navigateToLogin,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Login',
                            style: TextStyle(
                              fontSize: fontSize * 0.9,
                              fontWeight: FontWeight.w600,
                              color: isLoading
                                  ? AppColors.textSecondary.withOpacity(0.5)
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
