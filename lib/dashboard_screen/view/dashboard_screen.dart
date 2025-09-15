// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:autobiz_app/complete_kyc/view/complete_kyc_screen.dart';
import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/hosting_screen/presentation/notifier/refresh_data_notifier.dart';
import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_notifier.dart';
import 'package:autobiz_app/login_screen/view/login_screen.dart';
import 'package:autobiz_app/transaction_screen/presentation/model/get_history_request.dart';
import 'package:autobiz_app/transaction_screen/presentation/notifier/get_history_notifier.dart';
import 'package:autobiz_app/transaction_screen/presentation/notifier/recent_history_notifier.dart';
import 'package:autobiz_app/transaction_screen/view/transaction_screen.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with TickerProviderStateMixin {
  int currentAccountIndex = 0;
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadRecentTransactions());
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  void _loadRecentTransactions() {
    try {
      ref.read(recentHistoryNotifierProvider.notifier).recentHistory();

      final filterData = FilterData(
        process: 'all',
        startDate: DateTime.now()
            .subtract(Duration(days: 30))
            .toIso8601String(),
        endDate: DateTime.now().toIso8601String(),
        amountMin: 0,
        amountMax: 999999,
      );

      ref
          .read(getHistoryNotifierProvider.notifier)
          .getHistory(filterData: filterData);

      ref.read(refreshDataNotifierProvider.notifier).refreshData();
    } catch (e) {
      // Handle error silently
    }
  }

  // New method to refresh only wallet balance and monthly spending
  void _refreshWalletData() async {
    try {
      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                SizedBox(width: 12),
                Text('Refreshing wallet data...'),
              ],
            ),
            backgroundColor: AppColors.primary,
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }

      // Call the refresh data API
      await ref.read(refreshDataNotifierProvider.notifier).refreshData();

      // Force UI rebuild to show fresh data
      if (mounted) {
        setState(() {});
      }

      // Hide loading and show success
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text('Wallet data refreshed successfully!'),
              ],
            ),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } catch (e) {
      // If refresh fails, show error message
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Failed to refresh wallet data. Please try again.',
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.error,
            duration: Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }

  // Fixed Logout functionality
  void _handleLogout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Logout'),
          content: Text('Are you sure you want to logout?'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                // Close dialog first
                Navigator.of(context).pop();

                // Show logout message
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text('Logged out successfully'),
                      ],
                    ),
                    backgroundColor: AppColors.success,
                    duration: Duration(seconds: 1),
                    behavior: SnackBarBehavior.floating,
                  ),
                );

                // Navigate to login after a short delay
                Future.delayed(Duration(milliseconds: 40), () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                    (route) => false,
                  );
                });
              },
              child: Text(
                'Logout',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Navigate to Complete KYC Screen
  void _navigateToCompleteKyc() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CompleteKycScreen()),
    );
  }

  // Future<void> _launchKYCUrl() async {
  //   try {
  //     const url = 'https://autobiz.app/';
  //     final Uri uri = Uri.parse(url);

  //     // Try different launch modes in order of preference
  //     bool launched = false;

  //     // First try: External application (preferred)
  //     try {
  //       if (await canLaunchUrl(uri)) {
  //         launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  //       }
  //     } catch (e) {
  //       // Continue to next attempt
  //     }

  //     // Second try: Platform default
  //     if (!launched) {
  //       try {
  //         launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
  //       } catch (e) {
  //         // Continue to next attempt
  //       }
  //     }

  //     // Third try: In-app web view as fallback
  //     if (!launched) {
  //       try {
  //         launched = await launchUrl(uri, mode: LaunchMode.inAppWebView);
  //       } catch (e) {
  //         // Continue to error handling
  //       }
  //     }

  //     if (!launched) {
  //       throw 'Could not launch $url';
  //     }
  //   } catch (e) {
  //     // Show error message if URL can't be launched
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Row(
  //             children: [
  //               Icon(Icons.error_outline, color: Colors.white, size: 20),
  //               SizedBox(width: 8),
  //               Expanded(
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   mainAxisSize: MainAxisSize.min,
  //                   children: [
  //                     Text('Could not open KYC verification link'),
  //                     Text(
  //                       'Please visit https://autobiz.app/ manually',
  //                       style: TextStyle(fontSize: 12, color: Colors.white70),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //               // Copy URL button
  //               GestureDetector(
  //                 onTap: () async {
  //                   await Clipboard.setData(
  //                     ClipboardData(text: 'https://autobiz.app/'),
  //                   );
  //                   ScaffoldMessenger.of(context).showSnackBar(
  //                     SnackBar(
  //                       content: Text('URL copied to clipboard!'),
  //                       backgroundColor: AppColors.success,
  //                       duration: Duration(seconds: 2),
  //                     ),
  //                   );
  //                 },
  //                 child: Container(
  //                   padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  //                   decoration: BoxDecoration(
  //                     color: Colors.white24,
  //                     borderRadius: BorderRadius.circular(4),
  //                   ),
  //                   child: Text(
  //                     'Copy URL',
  //                     style: TextStyle(fontSize: 12, color: Colors.white),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //           backgroundColor: AppColors.error,
  //           duration: Duration(seconds: 5),
  //           behavior: SnackBarBehavior.floating,
  //           shape: RoundedRectangleBorder(
  //             borderRadius: BorderRadius.circular(8),
  //           ),
  //         ),
  //       );
  //     }
  //   }
  // }

  void _initializeTabController(int accountCount) {
    if (_tabController?.length != accountCount) {
      _tabController?.dispose();
      _tabController = TabController(
        length: accountCount,
        vsync: this,
        initialIndex: 0,
      );
    }
  }

  Widget _buildAccountCard(Map<String, dynamic> account) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account['bank_name']?.toString() ?? 'Unknown Bank',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  account['account_number']?.toString() ?? 'N/A',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (account['customer_name'] != null) ...[
                  SizedBox(height: 2),
                  Text(
                    account['customer_name'].toString(),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (account['payment_gateway'] != null) ...[
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      account['payment_gateway'].toString(),
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (account['account_number'] != null)
            GestureDetector(
              onTap: () async {
                try {
                  await Clipboard.setData(
                    ClipboardData(text: account['account_number'].toString()),
                  );
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.white,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Account number copied to clipboard!',
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: AppColors.success,
                        duration: Duration(seconds: 2),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to copy account number'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                }
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.success,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Copy',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Helper method to get transaction icon based on purpose and process
  IconData _getTransactionIcon(Map<String, dynamic> transaction) {
    String? purpose = transaction['purpose']?.toString().toLowerCase() ?? '';
    String? process = transaction['process']?.toString().toLowerCase() ?? '';

    // Check process type first
    if (process.contains('in')) {
      return Icons.account_balance_wallet; // Money coming in
    } else if (process.contains('out')) {
      return Icons.payment; // Money going out
    }

    // Check purpose keywords
    if (purpose.contains('mtn') ||
        purpose.contains('airtel') ||
        purpose.contains('glo') ||
        purpose.contains('9mobile')) {
      return Icons.phone_android; // Airtime/Data
    } else if (purpose.contains('domain')) {
      return Icons.domain;
    } else if (purpose.contains('hosting')) {
      return Icons.cloud;
    } else if (purpose.contains('ssl') || purpose.contains('security')) {
      return Icons.security;
    } else if (purpose.contains('email')) {
      return Icons.email;
    } else if (purpose.contains('funding') || purpose.contains('deposit')) {
      return Icons.account_balance_wallet;
    } else if (purpose.contains('payment') || purpose.contains('transaction')) {
      return Icons.payment;
    } else if (purpose.contains('refund')) {
      return Icons.refresh;
    }

    return Icons.receipt; // Default icon
  }

  @override
  Widget build(BuildContext context) {
    final loginState = ref.watch(loginScreenNotifierProvider);
    final recentHistoryState = ref.watch(recentHistoryNotifierProvider);
    final getHistoryState = ref.watch(getHistoryNotifierProvider);
    final refreshState = ref.watch(refreshDataNotifierProvider);
    final loginData = loginState.loginScreenResponse?.data;

    // Get fresh wallet data from refresh response if available
    final refreshData = refreshState.refreshDataResponse?.data;
    final walletBalance =
        refreshData?.walletBalance ?? loginData?.walletBalance ?? '0.00';
    final monthlySpending =
        refreshData?.totalAmountSpentThisMonth?.toString() ??
        loginData?.totalAmountSpentThisMonth ??
        '0';

    // Parse userAutoWalletAccount properly
    List<Map<String, dynamic>> userWalletAccounts = [];
    try {
      if (loginData?.userAutoWalletAccount != null &&
          loginData!.userAutoWalletAccount!.isNotEmpty) {
        userWalletAccounts = loginData.userAutoWalletAccount!
            .cast<Map<String, dynamic>>();
      }
    } catch (e) {
      // Handle parsing error
      userWalletAccounts = [];
    }

    final hasRealAccounts = userWalletAccounts.isNotEmpty;

    // Initialize tab controller if we have multiple accounts
    if (userWalletAccounts.length > 1) {
      _initializeTabController(userWalletAccounts.length);
    }

    final isLoadingTransactions =
        (recentHistoryState.recentHistoryState.isLoading) ||
        (getHistoryState.getHistoryState.isLoading);

    // Get recent transactions
    List<Map<String, dynamic>> allTransactions = [];

    try {
      if (recentHistoryState.recentHistoryResponse?.data != null &&
          recentHistoryState.recentHistoryResponse!.data!.isNotEmpty) {
        allTransactions.addAll(
          recentHistoryState.recentHistoryResponse!.data!
              .cast<Map<String, dynamic>>(),
        );
      }

      if (getHistoryState.getHistoryResponse?.data != null &&
          getHistoryState.getHistoryResponse!.data!.isNotEmpty) {
        for (var item
            in getHistoryState.getHistoryResponse!.data!
                .cast<Map<String, dynamic>>()) {
          bool alreadyExists = allTransactions.any(
            (existingItem) =>
                existingItem['wallet_id'] == item['wallet_id'] ||
                (existingItem['purpose'] == item['purpose'] &&
                    existingItem['date'] == item['date']),
          );
          if (!alreadyExists) {
            allTransactions.add(item);
          }
        }
      }
    } catch (e) {
      // Handle error
    }

    final transactions = allTransactions.take(5).toList();

    // Get screen dimensions for responsive design
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final isSmallScreen = screenWidth < 360;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            // Main content
            RefreshIndicator(
              onRefresh: () async {
                _loadRecentTransactions();
                _refreshWalletData(); // This will refresh wallet balance and monthly spending
              },
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Add top padding to account for logout button
                    SizedBox(height: 40),

                    // Header with user's name - Responsive
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.of(context).size.width * 0.02,
                        vertical: 8,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          double screenWidth = MediaQuery.of(
                            context,
                          ).size.width;
                          bool isSmallScreen = screenWidth < 360;
                          bool isMediumScreen =
                              screenWidth >= 360 && screenWidth < 400;

                          return Column(
                            children: [
                              Text(
                                'Welcome back${loginData?.fullname != null ? ', ${loginData!.fullname}!' : '!'}',
                                style: TextStyle(
                                  fontSize: isSmallScreen
                                      ? 18
                                      : isMediumScreen
                                      ? 22
                                      : 24,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Manage your hosting services',
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 12 : 14,
                                  color: AppColors.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.025,
                    ),

                    // Wallet Card - Responsive
                    Container(
                      width: double.infinity,
                      constraints: BoxConstraints(
                        minHeight: MediaQuery.of(context).size.height * 0.12,
                        maxWidth: MediaQuery.of(context).size.width * 0.95,
                      ),
                      padding: EdgeInsets.all(
                        MediaQuery.of(context).size.width * 0.04,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.secondary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '₦$walletBalance',
                            style: TextStyle(
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.06,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Wallet Balance',
                            style: TextStyle(
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.035,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: MediaQuery.of(context).size.height * 0.02),

                    // Account Section - Responsive
                    Container(
                      width: double.infinity,
                      constraints: BoxConstraints(
                        minHeight: MediaQuery.of(context).size.height * 0.15,
                        maxWidth: MediaQuery.of(context).size.width * 0.95,
                      ),
                      padding: EdgeInsets.all(
                        MediaQuery.of(context).size.width * 0.035,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  hasRealAccounts
                                      ? 'Wallet Accounts'
                                      : 'Account Numbers',
                                  style: TextStyle(
                                    fontSize:
                                        MediaQuery.of(context).size.width *
                                        0.04,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (userWalletAccounts.length > 1)
                                Text(
                                  '${(_tabController?.index ?? 0) + 1} of ${userWalletAccounts.length}',
                                  style: TextStyle(
                                    fontSize:
                                        MediaQuery.of(context).size.width *
                                        0.03,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.015,
                          ),

                          // Check if user has any wallet account
                          if (!hasRealAccounts) ...[
                            // Show KYC message when no wallet account
                            Container(
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.error.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.error.withOpacity(0.3),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.warning_rounded,
                                    color: AppColors.error,
                                    size: 32,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'No Account Found',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'To get your account number, please complete your KYC verification.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 12),
                                  GestureDetector(
                                    onTap:
                                        _navigateToCompleteKyc, // Changed from _launchKYCUrl
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'Complete KYC',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ] else ...[
                            // Show wallet accounts with TabController for multiple accounts
                            if (userWalletAccounts.length > 1) ...[
                              // Tab controller for multiple accounts
                              TabBar(
                                controller: _tabController,
                                isScrollable: true,
                                labelColor: AppColors.primary,
                                unselectedLabelColor: AppColors.textSecondary,
                                indicatorColor: AppColors.primary,
                                labelStyle: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                                unselectedLabelStyle: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.normal,
                                ),
                                tabs: userWalletAccounts.asMap().entries.map((
                                  entry,
                                ) {
                                  final index = entry.key;
                                  final account = entry.value;
                                  return Tab(
                                    text:
                                        '${account['bank_name'] ?? "Bank"} ${index + 1}',
                                  );
                                }).toList(),
                              ),
                              SizedBox(height: 12),
                              SizedBox(
                                height: 140,
                                child: TabBarView(
                                  controller: _tabController,
                                  children: userWalletAccounts
                                      .map(
                                        (account) => _buildAccountCard(account),
                                      )
                                      .toList(),
                                ),
                              ),
                            ] else ...[
                              // Single account display
                              _buildAccountCard(userWalletAccounts[0]),
                            ],
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: MediaQuery.of(context).size.height * 0.02),

                    // Stats Grid - Responsive without refresh icons
                    LayoutBuilder(
                      builder: (context, constraints) {
                        double screenWidth = MediaQuery.of(context).size.width;
                        bool isNarrow = screenWidth < 350;

                        Widget buildStatCard(
                          String value,
                          String label,
                          IconData icon,
                        ) {
                          return Container(
                            constraints: BoxConstraints(
                              minHeight:
                                  MediaQuery.of(context).size.height * 0.12,
                              maxWidth: screenWidth * 0.45,
                            ),
                            padding: EdgeInsets.all(
                              MediaQuery.of(context).size.width * 0.035,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.border),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  icon,
                                  color: AppColors.primary,
                                  size: screenWidth * 0.05,
                                ),
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.01,
                                ),
                                Text(
                                  value,
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.045,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 5),
                                Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.03,
                                    color: AppColors.textSecondary,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          );
                        }

                        if (isNarrow) {
                          return Column(
                            children: [
                              buildStatCard(
                                '${loginData?.connectedWebsites ?? 0}',
                                'Connected Sites',
                                Icons.language,
                              ),
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.015,
                              ),
                              buildStatCard(
                                '₦$monthlySpending',
                                'Monthly Spend',
                                Icons.trending_up,
                              ),
                            ],
                          );
                        } else {
                          return Row(
                            children: [
                              Expanded(
                                child: buildStatCard(
                                  '${loginData?.connectedWebsites ?? 0}',
                                  'Connected Sites',
                                  Icons.language,
                                ),
                              ),
                              SizedBox(
                                width: MediaQuery.of(context).size.width * 0.03,
                              ),
                              Expanded(
                                child: buildStatCard(
                                  '₦$monthlySpending',
                                  'Monthly Spend',
                                  Icons.trending_up,
                                ),
                              ),
                            ],
                          );
                        }
                      },
                    ),
                    SizedBox(height: MediaQuery.of(context).size.height * 0.02),

                    // Recent Activity - Responsive
                    Container(
                      width: double.infinity,
                      constraints: BoxConstraints(
                        minHeight: MediaQuery.of(context).size.height * 0.25,
                        maxWidth: MediaQuery.of(context).size.width * 0.95,
                      ),
                      padding: EdgeInsets.all(
                        MediaQuery.of(context).size.width * 0.035,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Recent Transactions',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          TransactionsScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  'View All',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.02,
                          ),

                          if (isLoadingTransactions) ...[
                            for (int i = 0; i < 3; i++)
                              Container(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[300],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            height: 14,
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              color: Colors.grey[300],
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                          ),
                                          SizedBox(height: 4),
                                          Container(
                                            height: 12,
                                            width: 100,
                                            decoration: BoxDecoration(
                                              color: Colors.grey[300],
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      height: 14,
                                      width: 60,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[300],
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ] else if (transactions.isNotEmpty) ...[
                            ...transactions.map((transaction) {
                              // Use purpose field instead of title
                              String title =
                                  transaction['purpose']?.toString() ??
                                  'Unknown Transaction';
                              String date =
                                  transaction['date']?.toString() ??
                                  'Unknown Date';
                              String? process = transaction['process']
                                  ?.toString();

                              // Format amount and determine transaction type
                              String amount = '₦0.00';
                              // ignore: unused_local_variable
                              bool isIncoming = false;
                              Color transactionColor = AppColors.textPrimary;

                              try {
                                if (transaction['amount'] != null) {
                                  double? amountValue = double.tryParse(
                                    transaction['amount'].toString(),
                                  );
                                  if (amountValue != null) {
                                    String formattedAmount =
                                        '₦${amountValue.abs().toStringAsFixed(2)}';

                                    // Determine if it's incoming or outgoing based on process
                                    if (process != null &&
                                        process.toLowerCase().contains('in')) {
                                      isIncoming = true;
                                      amount = '+$formattedAmount';
                                      transactionColor =
                                          Colors.green; // Green for incoming
                                    } else {
                                      isIncoming = false;
                                      amount = '-$formattedAmount';
                                      transactionColor =
                                          Colors.red; // Red for outgoing
                                    }
                                  }
                                }
                              } catch (e) {
                                amount = '₦0.00';
                              }

                              IconData icon = _getTransactionIcon(transaction);

                              return Container(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Color(0xFFF3F4F6),
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: transactionColor.withOpacity(
                                          0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        icon,
                                        size: 16,
                                        color: transactionColor,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            title,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textPrimary,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          SizedBox(height: 2),
                                          Row(
                                            children: [
                                              Text(
                                                date,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          amount,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color:
                                                transactionColor, // Use the determined color
                                          ),
                                        ),
                                        // SizedBox(height: 2),
                                        // Icon(
                                        //   Icons.arrow_forward_ios,
                                        //   size: 10,
                                        //   color: AppColors.textSecondary,
                                        // ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ] else ...[
                            // Show "No recent transactions found" message
                            Container(
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    color: AppColors.textSecondary,
                                    size: 18,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'No recent transactions found.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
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
                    SizedBox(height: MediaQuery.of(context).size.height * 0.06),

                    // Main CTA Button - Manage All Services
                    Container(
                      width: double.infinity,
                      height: MediaQuery.of(context).size.height * 0.06,
                      constraints: BoxConstraints(
                        minHeight: 45,
                        maxHeight: 60,
                        maxWidth: MediaQuery.of(context).size.width * 0.95,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.secondary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/websites');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'Manage Web Services',
                          style: TextStyle(
                            fontSize: MediaQuery.of(context).size.width * 0.04,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: MediaQuery.of(context).size.height * 0.02),
                  ],
                ),
              ),
            ),

            // Logout Button positioned in upper right
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: _handleLogout,
                  icon: Icon(
                    Icons.logout,
                    color: Colors.red,
                    size: isSmallScreen ? 20 : 24,
                  ),
                  tooltip: 'Logout',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
