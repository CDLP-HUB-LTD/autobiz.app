// ignore_for_file: sized_box_for_whitespace, unnecessary_to_list_in_spreads, deprecated_member_use, prefer_is_empty, use_build_context_synchronously

import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/model/purchase_hosting_request.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/notifier/get_hosting_notifier.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/notifier/purchase_hosting_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HostingScreen extends ConsumerStatefulWidget {
  final String domain;

  const HostingScreen({super.key, required this.domain});

  @override
  ConsumerState<HostingScreen> createState() => _HostingScreenState();
}

class _HostingScreenState extends ConsumerState<HostingScreen> {
  static const String _processName = 'au_mobile_website';
  bool isLoadingUpgrade = false;
  String? loadingPlanName; // Track which plan is being processed
  bool isLoadingDialog = false; // Track if dialog is loading

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadHostingData();
    });
  }

  void _loadHostingData() {
    ref
        .read(getHostingNotifierProvider.notifier)
        .getHosting(domain: widget.domain);
  }

  @override
  Widget build(BuildContext context) {
    final hostingState = ref.watch(getHostingNotifierProvider);
    final hostingData = hostingState.getHostingResponse?.data;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              'Hosting Management',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              widget.domain,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: hostingState.getHostingState.isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Loading hosting information...',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
          : hostingData == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: AppColors.error),
                  SizedBox(height: 16),
                  Text(
                    'Failed to load hosting data',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _loadHostingData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text('Retry', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () async => _loadHostingData(),
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Current Usage Card (Enhanced Design)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary,
                            AppColors.secondary ?? AppColors.primary,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current Usage',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 15),
                          if (hostingData.stats != null) ...[
                            _buildUsageRow(
                              'Bandwidth',
                              _extractUsedValue(
                                hostingData.stats!.bandwidthUsage ??
                                    '0 / 200,000 GB',
                              ),
                              _extractTotalValue(
                                hostingData.stats!.bandwidthUsage ??
                                    '0 / 200,000 GB',
                              ),
                              _calculateBandwidthPercentage(
                                hostingData.stats!.bandwidthUsage ?? '',
                              ),
                            ),
                            SizedBox(height: 15),
                            _buildUsageRow(
                              'Database Size',
                              _extractUsedValue(
                                hostingData.stats!.databaseUsage ??
                                    '0 MB / 2 GB',
                              ),
                              _extractTotalValue(
                                hostingData.stats!.databaseUsage ??
                                    '0 MB / 2 GB',
                              ),
                              _calculateDatabasePercentage(
                                hostingData.stats!.databaseUsage ?? '',
                              ),
                            ),
                          ] else ...[
                            _buildUsageRow(
                              'Bandwidth',
                              '0 GB',
                              '200,000 GB',
                              0.0,
                            ),
                            SizedBox(height: 15),
                            _buildUsageRow(
                              'Database Size',
                              '0 MB',
                              '2 GB',
                              0.0,
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: 20),

                    // Available Packages
                    Text(
                      'Available Packages',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 15),

                    // Hosting Plans
                    if (hostingData.hostingPlans?.isNotEmpty ?? false) ...[
                      ...hostingData.hostingPlans!.map((plan) {
                        final isCurrentPlan = plan.isCurrentPlan == 'yes';
                        final planName = plan.name ?? '';
                        final isLoading = loadingPlanName == planName;

                        return Padding(
                          padding: EdgeInsets.only(bottom: 15),
                          child: _buildPackageCard(
                            context,
                            plan.name ?? 'Unknown Plan',
                            '₦${_formatPrice(plan.price)}/mo',
                            '${_formatNumber(plan.transactionsPerMonth ?? 0)} transactions • ${plan.databaseSize ?? 'N/A'} GB database',
                            isCurrentPlan,
                            planName,
                            isLoading,
                          ),
                        );
                      }).toList(),
                    ] else ...[
                      // Default packages if no API data
                      _buildPackageCard(
                        context,
                        'Starter',
                        '₦9,999/mo',
                        '5GB Storage • 100GB Bandwidth • 1 Database',
                        false,
                        'starter',
                        loadingPlanName == 'starter',
                      ),
                      SizedBox(height: 15),
                      _buildPackageCard(
                        context,
                        'Professional',
                        '₦24,999/mo',
                        '25GB Storage • 500GB Bandwidth • 5 Databases',
                        hostingData.hosting?.toLowerCase() == 'professional',
                        'professional',
                        loadingPlanName == 'professional',
                      ),
                      SizedBox(height: 15),
                      _buildPackageCard(
                        context,
                        'Enterprise',
                        '₦49,999/mo',
                        '100GB Storage • Unlimited Bandwidth • Unlimited Databases',
                        false,
                        'enterprise',
                        loadingPlanName == 'enterprise',
                      ),
                      SizedBox(height: 15),
                      _buildPackageCard(
                        context,
                        'Premium',
                        '₦99,999/mo',
                        '500GB Storage • Unlimited Bandwidth • Dedicated Server',
                        false,
                        'premium',
                        loadingPlanName == 'premium',
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildUsageRow(
    String label,
    String used,
    String total,
    double percentage,
  ) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: Colors.white, fontSize: 14)),
            Text(
              '$used / $total',
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
          ],
        ),
        SizedBox(height: 5),
        Container(
          width: double.infinity,
          height: 6,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: percentage,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPackageCard(
    BuildContext context,
    String name,
    String price,
    String features,
    bool isCurrent,
    String planName,
    bool isLoading,
  ) {
    final bool canClick =
        !isLoadingUpgrade &&
        !isLoadingDialog; // Prevent clicking when loading dialog
    final bool isStarter = name.toLowerCase() == 'starter';
    final bool isLoadingThisPlan = loadingPlanName == planName;

    return GestureDetector(
      onTap: !canClick
          ? null
          : () async {
              if (isCurrent && isStarter) {
                // Show loading and then renewal dialog
                await _showModalWithLoading(
                  () => _showRenewalDialog(context, name, price, planName),
                );
              } else if (!isCurrent) {
                // Show loading and then upgrade dialog
                await _showModalWithLoading(
                  () => _showUpgradeDialog(context, name, price, planName),
                );
              }
              // Do nothing if current plan and not starter (no action needed)
            },
      child: Container(
        padding: EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isCurrent ? Color(0xFFF0F4FF) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isCurrent ? AppColors.primary : AppColors.border,
            width: isCurrent ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (isCurrent) ...[
                      SizedBox(width: 10),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Current',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Row(
                  children: [
                    Text(
                      price,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    if (isLoadingThisPlan) ...[
                      SizedBox(width: 10),
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    features,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                if (canClick &&
                    ((!isCurrent) || (isCurrent && isStarter)) &&
                    !isLoadingThisPlan)
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Show loading indicator before displaying modal
  Future<void> _showModalWithLoading(VoidCallback showModal) async {
    // Set loading state
    setState(() {
      isLoadingDialog = true;
    });

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Center(
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
                SizedBox(height: 16),
                Text(
                  'Loading package details...',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    // Simulate loading time
    await Future.delayed(Duration(milliseconds: 1000));

    // Close loading dialog
    Navigator.of(context).pop();

    // Reset loading state
    setState(() {
      isLoadingDialog = false;
    });

    // Show the actual modal
    showModal();
  }

  void _showRenewalDialog(
    BuildContext context,
    String packageName,
    String price,
    String planName,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            'Renew Package',
            style: TextStyle(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Renew your $packageName package?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppColors.textPrimary),
              ),
              SizedBox(height: 15),
              Container(
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground ?? Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Package:'),
                        Text(
                          '$packageName $price',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Renewal Period:'),
                        Text(
                          '1 Month',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Amount:'),
                        Text(
                          price,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Renewal will extend your current plan by 1 month.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      side: BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text('Cancel'),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _handleUpgrade(packageName, planName, isRenewal: true);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text('Renew', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _showUpgradeDialog(
    BuildContext context,
    String packageName,
    String price,
    String planName,
  ) {
    final hostingData = ref
        .watch(getHostingNotifierProvider)
        .getHostingResponse
        ?.data;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            'Upgrade Package',
            style: TextStyle(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Upgrade to $packageName package?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppColors.textPrimary),
              ),
              SizedBox(height: 15),
              Container(
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground ?? Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('New Plan:'),
                        Text(
                          '$packageName $price',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Current Plan:'),
                        Text(
                          '${hostingData?.hosting ?? 'Starter'} ₦${_getCurrentPlanPrice(hostingData?.hostingPlans)}/mo',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Prorated Amount:'),
                        Text(
                          _calculateProration(price, hostingData?.hostingPlans),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Changes will take effect immediately.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      side: BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text('Cancel'),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _handleUpgrade(packageName, planName);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Upgrade',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleUpgrade(
    String packageName,
    String planName, {
    bool isRenewal = false,
  }) async {
    final request = PurchaseHostingRequest(
      process: _processName,
      cmd: "purchase_hosting",
      domainName: widget.domain,
      planName: planName,
    );

    setState(() {
      isLoadingUpgrade = true;
      loadingPlanName = planName;
    });

    try {
      await ref
          .read(purchaseHostingNotifierProvider.notifier)
          .purchaseHosting(
            data: request,
            onSuccess: (message) {
              if (isRenewal) {
                _showRenewalSuccess(context, packageName);
              } else {
                _showUpgradeSuccess(context, packageName);
              }
              _loadHostingData(); // Refresh data
            },
            onError: (error) {
              _showErrorDialog(
                isRenewal ? 'Renewal Failed' : 'Upgrade Failed',
                'Insufficient balance. Please fund your wallet and try again',
              );
            },
          );
    } catch (e) {
      _showErrorDialog(
        isRenewal ? 'Renewal Failed' : 'Upgrade Failed',
        'An error occurred. Please try again.',
      );
    } finally {
      setState(() {
        isLoadingUpgrade = false;
        loadingPlanName = null;
      });
    }
  }

  void _showRenewalSuccess(BuildContext context, String packageName) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check, color: Colors.white, size: 30),
              ),
              SizedBox(height: 20),
              Text(
                'Renewal Successful!',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Text(
                'Your $packageName package has been renewed for another month.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              Container(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    // Refresh the page
                    _loadHostingData();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Continue',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showUpgradeSuccess(BuildContext context, String packageName) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check, color: Colors.white, size: 30),
              ),
              SizedBox(height: 20),
              Text(
                'Upgrade Successful!',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Text(
                'Your hosting package has been upgraded to $packageName.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              Container(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    // Refresh the page
                    _loadHostingData();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Continue',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.error,
            ),
            textAlign: TextAlign.center,
          ),
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            Container(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text('OK', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        );
      },
    );
  }

  // Helper methods for formatting and calculations
  String _formatPrice(String? price) {
    if (price == null) return 'N/A';
    try {
      final double priceValue = double.parse(price);
      if (priceValue >= 1000000) {
        return '${(priceValue / 1000000).toStringAsFixed(1)}M';
      } else if (priceValue >= 1000) {
        return '${(priceValue / 1000).toStringAsFixed(0)}K';
      } else {
        return priceValue.toStringAsFixed(0);
      }
    } catch (e) {
      return price;
    }
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(0)}K';
    } else {
      return number.toString();
    }
  }

  String _extractUsedValue(String usage) {
    try {
      final parts = usage.split(' / ');
      if (parts.length >= 1) {
        return parts[0].trim();
      }
    } catch (e) {
      // Fallback
    }
    return usage;
  }

  String _extractTotalValue(String usage) {
    try {
      final parts = usage.split(' / ');
      if (parts.length == 2) {
        return parts[1].trim();
      }
    } catch (e) {
      // Fallback
    }
    return '500 MB';
  }

  double _calculateBandwidthPercentage(String usage) {
    try {
      final parts = usage.split(' / ');
      if (parts.length == 2) {
        final used =
            double.tryParse(
              parts[0].replaceAll(',', '').replaceAll(RegExp(r'[^\d.]'), ''),
            ) ??
            0;
        final total =
            double.tryParse(parts[1].replaceAll(RegExp(r'[^\d.]'), '')) ?? 1;
        return (used / total).clamp(0.0, 1.0);
      }
    } catch (e) {
      // Fallback
    }
    return 0.0;
  }

  double _calculateDatabasePercentage(String usage) {
    try {
      final parts = usage.split(' / ');
      if (parts.length == 2) {
        final usedStr = parts[0].toLowerCase();
        final totalStr = parts[1].toLowerCase();

        double used = 0;
        double total = 0;

        if (usedStr.contains('mb')) {
          used = double.tryParse(usedStr.replaceAll('mb', '').trim()) ?? 0;
        } else if (usedStr.contains('gb')) {
          used =
              (double.tryParse(usedStr.replaceAll('gb', '').trim()) ?? 0) *
              1024;
        }

        if (totalStr.contains('mb')) {
          total = double.tryParse(totalStr.replaceAll('mb', '').trim()) ?? 1;
        } else if (totalStr.contains('gb')) {
          total =
              (double.tryParse(totalStr.replaceAll('gb', '').trim()) ?? 1) *
              1024;
        }

        return (used / total).clamp(0.0, 1.0);
      }
    } catch (e) {
      // Fallback
    }
    return 0.0;
  }

  String _getCurrentPlanPrice(List<dynamic>? plans) {
    if (plans == null) return '35';

    try {
      final plan = plans.firstWhere(
        (p) => p.isCurrentPlan == 'yes',
        orElse: () => null,
      );

      if (plan != null && plan.price != null) {
        return _formatPrice(plan.price.toString());
      }
    } catch (e) {
      // Fallback
    }
    return '35';
  }

  String _calculateProration(String price, List<dynamic>? plans) {
    // Extract price value and calculate prorated amount
    String priceValue = price.replaceAll(RegExp(r'[^\d.]'), '');
    double newPrice = double.tryParse(priceValue) ?? 0;

    // Get current plan price
    double currentPrice = 35000; // Default fallback
    if (plans != null) {
      try {
        final plan = plans.firstWhere(
          (p) => p.isCurrentPlan == 'yes',
          orElse: () => null,
        );

        if (plan != null && plan.price != null) {
          currentPrice = double.tryParse(plan.price.toString()) ?? 35000;
        }
      } catch (e) {
        // Use fallback
      }
    }

    double prorated =
        (newPrice - currentPrice) * 0.7; // Assuming 70% of month remaining

    if (prorated <= 0) {
      return '₦0.00';
    }
    return '₦${prorated.toStringAsFixed(2)}';
  }
}
