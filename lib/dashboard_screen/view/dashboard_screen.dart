// ignore_for_file: deprecated_member_use, curly_braces_in_flow_control_structures

import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/dashboard_screen/view/widgets/build_quick_widget.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_response.dart';
import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_notifier.dart';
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

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int currentAccountIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadRecentTransactions());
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
    } catch (e) {
      // Handle error silently
    }
  }

  @override
  Widget build(BuildContext context) {
    final loginState = ref.watch(loginScreenNotifierProvider);
    final recentHistoryState = ref.watch(recentHistoryNotifierProvider);
    final getHistoryState = ref.watch(getHistoryNotifierProvider);
    final loginData = loginState.loginScreenResponse?.data;

    final userWalletAccounts =
        loginData?.userAutoWalletAccount?.isNotEmpty == true
        ? loginData!.userAutoWalletAccount?.toList() ?? []
        : <UserAutoWalletAccount>[];

    final hasRealAccounts = userWalletAccounts.isNotEmpty;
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
                existingItem['id'] == item['id'] ||
                (existingItem['title'] == item['title'] &&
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

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            _loadRecentTransactions();
          },
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                // Header with user's name - Responsive
                LayoutBuilder(
                  builder: (context, constraints) {
                    bool isNarrow = constraints.maxWidth < 400;

                    return Column(
                      children: [
                        Text(
                          'Welcome back${loginData?.fullname != null ? ', ${loginData!.fullname}!' : '!'}',
                          style: TextStyle(
                            fontSize: isNarrow ? 20 : 24,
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
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    );
                  },
                ),
                SizedBox(height: 20),

                // Wallet Card - Responsive
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16),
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
                        '₦${loginData?.totalAmountSpentThisMonth?.toString() ?? '0.00'}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Monthly Spending',
                        style: TextStyle(fontSize: 14, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),

                // Account Section - Responsive
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(15),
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
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (userWalletAccounts.length > 1)
                            Text(
                              '${currentAccountIndex + 1} of ${userWalletAccounts.length}',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 10),
                      if (hasRealAccounts) ...[
                        SizedBox(
                          height: userWalletAccounts.length > 1 ? 140 : 120,
                          child: userWalletAccounts.length > 1
                              ? PageView.builder(
                                  onPageChanged: (index) {
                                    setState(() {
                                      currentAccountIndex = index;
                                    });
                                  },
                                  itemCount: userWalletAccounts.length,
                                  itemBuilder: (context, index) {
                                    final account = userWalletAccounts[index];
                                    return Container(
                                      margin: EdgeInsets.only(right: 8),
                                      padding: EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: AppColors.border,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      account.bankName ??
                                                          'Unknown Bank',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: AppColors
                                                            .textPrimary,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    SizedBox(height: 4),
                                                    Text(
                                                      account.accountNumber ??
                                                          'N/A',
                                                      style: TextStyle(
                                                        fontFamily: 'monospace',
                                                        fontSize: 14,
                                                        color: AppColors
                                                            .textPrimary,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                    if (account.customerName !=
                                                        null) ...[
                                                      SizedBox(height: 2),
                                                      Text(
                                                        account.customerName!,
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color: AppColors
                                                              .textSecondary,
                                                        ),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                              if (account.accountNumber != null)
                                                GestureDetector(
                                                  onTap: () async {
                                                    try {
                                                      await Clipboard.setData(
                                                        ClipboardData(
                                                          text: account
                                                              .accountNumber!,
                                                        ),
                                                      );
                                                      if (mounted) {
                                                        ScaffoldMessenger.of(
                                                          context,
                                                        ).showSnackBar(
                                                          SnackBar(
                                                            content: Row(
                                                              children: [
                                                                Icon(
                                                                  Icons
                                                                      .check_circle,
                                                                  color: Colors
                                                                      .white,
                                                                  size: 20,
                                                                ),
                                                                SizedBox(
                                                                  width: 8,
                                                                ),
                                                                Expanded(
                                                                  child: Text(
                                                                    'Account number copied to clipboard!',
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            backgroundColor:
                                                                AppColors
                                                                    .success,
                                                            duration: Duration(
                                                              seconds: 2,
                                                            ),
                                                            behavior:
                                                                SnackBarBehavior
                                                                    .floating,
                                                            shape: RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    8,
                                                                  ),
                                                            ),
                                                          ),
                                                        );
                                                      }
                                                    } catch (e) {
                                                      if (mounted) {
                                                        ScaffoldMessenger.of(
                                                          context,
                                                        ).showSnackBar(
                                                          SnackBar(
                                                            content: Text(
                                                              'Failed to copy account number',
                                                            ),
                                                            backgroundColor:
                                                                AppColors.error,
                                                          ),
                                                        );
                                                      }
                                                    }
                                                  },
                                                  child: Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                          vertical: 6,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: AppColors.success,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      'Copy',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                          if (account.paymentGateway !=
                                              null) ...[
                                            SizedBox(height: 8),
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.primary
                                                    .withOpacity(0.1),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                account.paymentGateway!,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: AppColors.primary,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                          if (userWalletAccounts.length >
                                              1) ...[
                                            SizedBox(height: 8),
                                            Row(
                                              children: userWalletAccounts
                                                  .asMap()
                                                  .entries
                                                  .map((entry) {
                                                    return Container(
                                                      width: 8,
                                                      height: 8,
                                                      margin: EdgeInsets.only(
                                                        right: 4,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        color:
                                                            entry.key == index
                                                            ? AppColors.primary
                                                            : AppColors.border,
                                                      ),
                                                    );
                                                  })
                                                  .toList(),
                                            ),
                                          ],
                                        ],
                                      ),
                                    );
                                  },
                                )
                              : Container(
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
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              userWalletAccounts[0].bankName ??
                                                  'Unknown Bank',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textPrimary,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            SizedBox(height: 4),
                                            Text(
                                              userWalletAccounts[0]
                                                      .accountNumber ??
                                                  'N/A',
                                              style: TextStyle(
                                                fontFamily: 'monospace',
                                                fontSize: 14,
                                                color: AppColors.textPrimary,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            if (userWalletAccounts[0]
                                                    .customerName !=
                                                null) ...[
                                              SizedBox(height: 2),
                                              Text(
                                                userWalletAccounts[0]
                                                    .customerName!,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      if (userWalletAccounts[0].accountNumber !=
                                          null)
                                        GestureDetector(
                                          onTap: () async {
                                            try {
                                              await Clipboard.setData(
                                                ClipboardData(
                                                  text: userWalletAccounts[0]
                                                      .accountNumber!,
                                                ),
                                              );
                                              if (mounted) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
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
                                                    backgroundColor:
                                                        AppColors.success,
                                                    duration: Duration(
                                                      seconds: 2,
                                                    ),
                                                    behavior: SnackBarBehavior
                                                        .floating,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                  ),
                                                );
                                              }
                                            } catch (e) {
                                              if (mounted) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Failed to copy account number',
                                                    ),
                                                    backgroundColor:
                                                        AppColors.error,
                                                  ),
                                                );
                                              }
                                            }
                                          },
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.success,
                                              borderRadius:
                                                  BorderRadius.circular(6),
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
                                ),
                        ),
                      ] else ...[
                        Container(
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
                                      'Account Number',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      loginData?.userSettings?.userCode ??
                                          loginData?.username ??
                                          'N/A',
                                      style: TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 14,
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (loginData?.userSettings?.phone !=
                                        null) ...[
                                      SizedBox(height: 2),
                                      Text(
                                        'Phone: ${loginData!.userSettings!.phone}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (loginData?.userSettings?.userCode != null)
                                GestureDetector(
                                  onTap: () async {
                                    try {
                                      await Clipboard.setData(
                                        ClipboardData(
                                          text: loginData!
                                              .userSettings!
                                              .userCode!,
                                        ),
                                      );
                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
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
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Failed to copy account number',
                                            ),
                                            backgroundColor: AppColors.error,
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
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
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: 16),

                // Stats Grid - Responsive
                LayoutBuilder(
                  builder: (context, constraints) {
                    bool isNarrow = constraints.maxWidth < 350;

                    Widget buildStatCard(
                      String value,
                      String label,
                      IconData icon,
                    ) {
                      return Container(
                        padding: EdgeInsets.all(15),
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
                          children: [
                            Icon(icon, color: AppColors.primary, size: 20),
                            SizedBox(height: 8),
                            Text(
                              value,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 5),
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 12,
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
                          SizedBox(height: 12),
                          buildStatCard(
                            '₦${loginData?.totalAmountSpentThisMonth ?? 0}',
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
                          SizedBox(width: 12),
                          Expanded(
                            child: buildStatCard(
                              '₦${loginData?.totalAmountSpentThisMonth ?? 0}',
                              'Monthly Spend',
                              Icons.trending_up,
                            ),
                          ),
                        ],
                      );
                    }
                  },
                ),
                SizedBox(height: 16),

                // Recent Activity - Responsive
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(15),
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
                                  builder: (context) => TransactionsScreen(),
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
                      SizedBox(height: 15),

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
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Container(
                                        height: 12,
                                        width: 100,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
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
                          String title =
                              transaction['title']?.toString() ??
                              'Unknown Transaction';
                          String date =
                              transaction['date']?.toString() ?? 'Unknown Date';
                          String? category = transaction['category']
                              ?.toString()
                              .toLowerCase();

                          // Format amount
                          String amount = '₦0.00';
                          try {
                            if (transaction['amount'] != null) {
                              String amountStr = transaction['amount']
                                  .toString();
                              double? amountValue = double.tryParse(
                                amountStr.replaceAll(RegExp(r'[^\d.-]'), ''),
                              );
                              if (amountValue != null) {
                                String formattedAmount =
                                    '₦${amountValue.abs().toStringAsFixed(2)}';
                                amount = amountValue >= 0
                                    ? '+$formattedAmount'
                                    : '-$formattedAmount';
                              }
                            }
                          } catch (e) {
                            amount = '₦0.00';
                          }

                          // Get icon
                          IconData icon = Icons.receipt;
                          try {
                            String? titleLower =
                                transaction['title']
                                    ?.toString()
                                    .toLowerCase() ??
                                '';

                            if (category != null) {
                              switch (category) {
                                case 'domain':
                                  icon = Icons.domain;
                                  break;
                                case 'hosting':
                                  icon = Icons.cloud;
                                  break;
                                case 'security':
                                case 'ssl':
                                  icon = Icons.security;
                                  break;
                                case 'email':
                                  icon = Icons.email;
                                  break;
                                case 'upgrade':
                                case 'bandwidth':
                                  icon = Icons.trending_up;
                                  break;
                                case 'deposit':
                                case 'wallet':
                                  icon = Icons.account_balance_wallet;
                                  break;
                                case 'refund':
                                  icon = Icons.refresh;
                                  break;
                                case 'payment':
                                  icon = Icons.payment;
                                  break;
                                default:
                                  icon = Icons.receipt;
                                  break;
                              }
                            } else {
                              // Fallback based on title keywords
                              if (titleLower.contains('domain')) {
                                icon = Icons.domain;
                              } else if (titleLower.contains('hosting'))
                                icon = Icons.cloud;
                              else if (titleLower.contains('ssl') ||
                                  titleLower.contains('security'))
                                icon = Icons.security;
                              else if (titleLower.contains('email'))
                                icon = Icons.email;
                              else if (titleLower.contains('wallet') ||
                                  titleLower.contains('deposit'))
                                icon = Icons.account_balance_wallet;
                              else if (titleLower.contains('refund'))
                                icon = Icons.refresh;
                              else if (titleLower.contains('payment'))
                                icon = Icons.payment;
                            }
                          } catch (e) {
                            icon = Icons.receipt;
                          }

                          bool isPositive = amount.startsWith('+');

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
                                    color:
                                        (isPositive
                                                ? AppColors.success
                                                : AppColors.primary)
                                            .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    icon,
                                    size: 16,
                                    color: isPositive
                                        ? AppColors.success
                                        : AppColors.primary,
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
                                      Text(
                                        date,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      amount,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isPositive
                                            ? AppColors.success
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      size: 10,
                                      color: AppColors.textSecondary,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),
                      ] else ...[
                        // Show account creation info when no transactions
                        Container(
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
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.account_circle,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Account Created',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textPrimary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      loginData?.userSettings?.whenjoined !=
                                              null
                                          ? () {
                                              final date = loginData!
                                                  .userSettings!
                                                  .whenjoined!;
                                              final now = DateTime.now();
                                              final difference = now.difference(
                                                date,
                                              );

                                              if (difference.inDays == 0) {
                                                return 'Today';
                                              } else if (difference.inDays ==
                                                  1) {
                                                return 'Yesterday';
                                              } else if (difference.inDays <
                                                  7) {
                                                return '${difference.inDays} days ago';
                                              } else {
                                                return '${date.day}/${date.month}/${date.year}';
                                              }
                                            }()
                                          : 'N/A',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (loginData?.userSettings?.lastvisitdate != null)
                          Container(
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
                                    color: AppColors.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.login,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Last Visit',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textPrimary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        () {
                                          final date = loginData!
                                              .userSettings!
                                              .lastvisitdate!;
                                          final now = DateTime.now();
                                          final difference = now.difference(
                                            date,
                                          );

                                          if (difference.inDays == 0) {
                                            return 'Today';
                                          } else if (difference.inDays == 1) {
                                            return 'Yesterday';
                                          } else if (difference.inDays < 7) {
                                            return '${difference.inDays} days ago';
                                          } else {
                                            return '${date.day}/${date.month}/${date.year}';
                                          }
                                        }(),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Container(
                          padding: EdgeInsets.all(12),
                          margin: EdgeInsets.only(top: 8),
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
                                  'No recent transactions. Start using our services to see your activity here!',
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
                SizedBox(height: 16),

                // Quick Actions - Responsive
                LayoutBuilder(
                  builder: (context, constraints) {
                    bool isNarrow = constraints.maxWidth < 350;

                    if (isNarrow) {
                      return Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: buildQuickAction(
                              context,
                              'Websites',
                              Icons.language,
                              () => Navigator.pushNamed(context, '/websites'),
                            ),
                          ),
                          SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: buildQuickAction(
                              context,
                              'Hosting',
                              Icons.dns,
                              () => Navigator.pushNamed(context, '/hosting'),
                            ),
                          ),
                        ],
                      );
                    } else {
                      return Row(
                        children: [
                          Expanded(
                            child: buildQuickAction(
                              context,
                              'Websites',
                              Icons.language,
                              () => Navigator.pushNamed(context, '/websites'),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: buildQuickAction(
                              context,
                              'Hosting',
                              Icons.dns,
                              () => Navigator.pushNamed(context, '/hosting'),
                            ),
                          ),
                        ],
                      );
                    }
                  },
                ),
                SizedBox(height: 16),

                // KYC Status if available - Responsive
                if (loginData?.kyc != null) ...[
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: () {
                        final kyc = loginData!.kyc!;
                        if (kyc.isBvnVerified == "1" &&
                            kyc.isNinVerified == "1") {
                          return AppColors.success.withOpacity(0.1);
                        } else if (kyc.isBvnVerified == "1" ||
                            kyc.isNinVerified == "1") {
                          return Colors.orange.withOpacity(0.1);
                        } else {
                          return AppColors.error.withOpacity(0.1);
                        }
                      }(),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: () {
                          final kyc = loginData!.kyc!;
                          if (kyc.isBvnVerified == "1" &&
                              kyc.isNinVerified == "1") {
                            return AppColors.success;
                          } else if (kyc.isBvnVerified == "1" ||
                              kyc.isNinVerified == "1") {
                            return Colors.orange;
                          } else {
                            return AppColors.error;
                          }
                        }(),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          () {
                            final kyc = loginData!.kyc!;
                            if (kyc.isBvnVerified == "1" &&
                                kyc.isNinVerified == "1") {
                              return Icons.verified;
                            } else if (kyc.isBvnVerified == "1" ||
                                kyc.isNinVerified == "1") {
                              return Icons.pending;
                            } else {
                              return Icons.warning;
                            }
                          }(),
                          color: () {
                            final kyc = loginData!.kyc!;
                            if (kyc.isBvnVerified == "1" &&
                                kyc.isNinVerified == "1") {
                              return AppColors.success;
                            } else if (kyc.isBvnVerified == "1" ||
                                kyc.isNinVerified == "1") {
                              return Colors.orange;
                            } else {
                              return AppColors.error;
                            }
                          }(),
                          size: 20,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'KYC Verification',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'BVN: ${loginData?.kyc!.isBvnVerified == "1" ? "Verified" : "Pending"} • '
                                'NIN: ${loginData?.kyc!.isNinVerified == "1" ? "Verified" : "Pending"}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                ],

                // Main CTA Button - Responsive
                Container(
                  width: double.infinity,
                  height: 50,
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
                      'Manage All Services',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
