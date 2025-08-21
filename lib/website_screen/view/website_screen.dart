// ignore_for_file: unused_element, unnecessary_to_list_in_spreads, use_build_context_synchronously, sized_box_for_whitespace, no_leading_underscores_for_local_identifiers

import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/hosting_screen/view/hosting_screen.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/buy_mtn_share_count/presentation/model/buy_mtn_share_count_request.dart';
import 'package:autobiz_app/website_screen/buy_mtn_share_count/presentation/notifier/buy_mtn_share_count_notifier.dart';
import 'package:autobiz_app/website_screen/deploy_backend/presentation/model/deploy_backened_request.dart';
import 'package:autobiz_app/website_screen/deploy_backend/presentation/notifier/deploy_backened_notifier.dart';
import 'package:autobiz_app/website_screen/deploy_frontend/presentation/model/deploy_frontend_request.dart';
import 'package:autobiz_app/website_screen/deploy_frontend/presentation/notifier/deploy_frontend_notifier.dart';
import 'package:autobiz_app/website_screen/get_current_unit/presentation/model/get_current_limit_response.dart';
import 'package:autobiz_app/website_screen/get_current_unit/presentation/notifier/get_current_limit_notifier.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/model/get_hosting_response.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/notifier/get_hosting_notifier.dart';
import 'package:autobiz_app/website_screen/presentation/model/get_connected_website_response.dart';
import 'package:autobiz_app/website_screen/presentation/notifier/get_connected_website_notifier.dart';
import 'package:autobiz_app/website_screen/presentation/notifier/get_connected_website_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WebsitesScreen extends ConsumerStatefulWidget {
  const WebsitesScreen({super.key});

  @override
  ConsumerState<WebsitesScreen> createState() => _WebsitesScreenState();
}

class _WebsitesScreenState extends ConsumerState<WebsitesScreen> {
  // Constants
  static const String _processName = 'au_mobile_website';

  // State variables
  GetCurrentUnitResponse? data;
  HostingData? hostingData;
  bool isLoadingFrontendDeploy = false;
  bool isLoadingBackendDeploy = false;
  bool isLoadingMTN = false;
  bool isLoadingHosting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadWebsites();
    });
  }

  void _loadWebsites() {
    ref
        .read(getConnectedWebsiteNotifierProvider.notifier)
        .getConnectedWebsite();
  }

  Future<void> _loadCurrentUnit(String domain) async {
    // Ensure domain is lowercase for API compatibility
    final lowercaseDomain = domain.toLowerCase();

    await ref
        .read(getCurrentUnitNotifierProvider.notifier)
        .getCurrentUnit(domain: lowercaseDomain);
    ref
        .read(getHostingNotifierProvider.notifier)
        .getHosting(domain: lowercaseDomain);
  }

  @override
  Widget build(BuildContext context) {
    final websiteState = ref.watch(getConnectedWebsiteNotifierProvider);
    final getCurrentUnitState = ref.watch(getCurrentUnitNotifierProvider);
    data = getCurrentUnitState.getCurrentUnitResponse;
    final getHostingState = ref.watch(getHostingNotifierProvider);
    hostingData = getHostingState.getHostingResponse?.data;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Connected Websites',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: _buildBody(websiteState),
    );
  }

  Widget _buildWebsitesList(GetConnectedWebsiteResponse? response) {
    final websites = response?.data ?? [];

    if (websites.isEmpty) {
      return _buildEmptyState(response?.serverMessage);
    }

    return RefreshIndicator(
      onRefresh: () async {
        _loadWebsites();
      },
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${websites.length} Connected Website${websites.length != 1 ? 's' : ''}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 15),
            ...websites
                .map(
                  (website) => Padding(
                    padding: EdgeInsets.only(bottom: 15),
                    child: _buildWebsiteCard(context, website),
                  ),
                )
                .toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(GetConnectedWebsiteState websiteState) {
    if (websiteState.getConnectedWebsiteState.isLoading) {
      return _buildLoadingState();
    }

    if (websiteState.errorMessage != null) {
      return _buildErrorState(websiteState.errorMessage!);
    }

    return _buildWebsitesList(
      websiteState.getConnectedWebsiteState == LoadState.idle
          ? websiteState.getConnectedWebsiteResponse
          : null,
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
          SizedBox(height: 16),
          Text(
            'Loading your websites...',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.error),
            SizedBox(height: 16),
            Text(
              'Failed to load websites',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 8),
            Text(
              error,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                _loadWebsites();
              },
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
      ),
    );
  }

  Widget _buildEmptyState([String? message]) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.language_outlined,
              size: 64,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: 16),
            Text(
              'No Connected Websites',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 8),
            Text(
              message ??
                  'You haven\'t connected any websites yet. Add your first website to get started.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Navigate to add website screen
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text('Add Website', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWebsiteCard(BuildContext context, GetConnectedDatum website) {
    return Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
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
          // Header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      website.domainName ?? 'N/A',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4),
                    if (website.domainUrl != null &&
                        website.domainUrl!.isNotEmpty)
                      Text(
                        website.domainUrl!,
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
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: website.status == 'active'
                      ? Color(0xFFD1FAE5)
                      : Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  website.status?.toUpperCase() ?? 'N/A',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: website.status == 'active'
                        ? Color(0xFF065F46)
                        : Color(0xFF991B1B),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 15),

          // Action Buttons - Responsive Grid
          LayoutBuilder(
            builder: (context, constraints) {
              // Determine number of columns based on screen width
              int crossAxisCount = constraints.maxWidth < 300 ? 1 : 2;
              double childAspectRatio = constraints.maxWidth < 300 ? 4 : 3;

              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: childAspectRatio,
                children: [
                  _buildActionButton(
                    context,
                    'Deploy Frontend',
                    isLoadingFrontendDeploy
                        ? null
                        : () => _showConfirmDialog(
                            context,
                            'Deploy Frontend',
                            website.domainUrl ?? website.domainName ?? 'N/A',
                            website,
                          ),
                    isLoadingFrontendDeploy,
                  ),
                  _buildActionButton(
                    context,
                    'Deploy Backend',
                    isLoadingBackendDeploy
                        ? null
                        : () => _showConfirmDialog(
                            context,
                            'Deploy Backend',
                            website.domainUrl ?? website.domainName ?? 'N/A',
                            website,
                          ),
                    isLoadingBackendDeploy,
                  ),
                  _buildActionButton(
                    context,
                    'MTN Shares',
                    isLoadingMTN ? null : () => _showMTNModal(context, website),
                    isLoadingMTN,
                  ),
                  _buildActionButton(
                    context,
                    'Manage Hosting',
                    isLoadingHosting
                        ? null
                        : () => _navigateToHostingScreen(context, website),
                    isLoadingHosting,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String text,
    VoidCallback? onPressed,
    bool isLoading,
  ) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: onPressed == null
            ? Colors.grey.shade200
            : Colors.white,
        foregroundColor: onPressed == null
            ? Colors.grey
            : AppColors.textPrimary,
        side: BorderSide(
          color: onPressed == null ? Colors.grey.shade300 : AppColors.border,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      child: isLoading
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(
              text,
              style: TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
    );
  }

  void _showConfirmDialog(
    BuildContext context,
    String action,
    String domain,
    GetConnectedDatum website,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            action,
            style: TextStyle(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Are you sure you want to ${action.toLowerCase()} for $domain?',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                if (website.id != null) ...[
                  SizedBox(height: 10),
                  Text(
                    'Website ID: ${website.id}',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ],
            ),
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
                      _performAction(context, action, domain, website);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Confirm',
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

  Future<void> _performAction(
    BuildContext context,
    String action,
    String domain,
    GetConnectedDatum website,
  ) async {
    if (action == 'Deploy Frontend') {
      await _handleDeployFrontend(domain);
    } else if (action == 'Deploy Backend') {
      await _handleDeployBackend(domain);
    }
  }

  Future<void> _handleDeployFrontend(String domain) async {
    final request = DeployFrontendRequest(
      process: _processName,
      cmd: "deploy_frontend",
      domainName: domain.toLowerCase(),
    );

    setState(() => isLoadingFrontendDeploy = true);

    try {
      await ref
          .read(deployFrontendNotifierProvider.notifier)
          .deployFrontend(
            data: request,
            onSuccess: (success) {
              _showActionSuccess(context, 'Frontend Deployment', domain);
            },
            onError: (error) {
              _showErrorDialog(
                context,
                'Deployment Failed',
                'Failed to deploy frontend. Please try again.',
              );
            },
          );
    } catch (e) {
      _showErrorDialog(
        context,
        'Deployment Failed',
        'An error occurred. Please try again.',
      );
    } finally {
      setState(() => isLoadingFrontendDeploy = false);
    }
  }

  Future<void> _handleDeployBackend(String domain) async {
    final request = DeployBackendRequest(
      process: _processName,
      cmd: "deploy_backend",
      domainName: domain.toLowerCase(),
    );

    setState(() => isLoadingBackendDeploy = true);

    try {
      await ref
          .read(deployBackendNotifierProvider.notifier)
          .deployBackend(
            data: request,
            onSuccess: (success) {
              _showActionSuccess(context, 'Backend Deployment', domain);
            },
            onError: (error) {
              _showErrorDialog(
                context,
                'Deployment Failed',
                'Failed to deploy backend. Please try again.',
              );
            },
          );
    } catch (e) {
      _showErrorDialog(
        context,
        'Deployment Failed',
        'An error occurred. Please try again.',
      );
    } finally {
      setState(() => isLoadingBackendDeploy = false);
    }
  }

  void _showActionSuccess(BuildContext context, String action, String domain) {
    showDialog(
      context: context,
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
                'Action Successful!',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Text(
                '$action has been initiated for $domain.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              Container(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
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

  void _showErrorDialog(BuildContext context, String title, String message) {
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

  void _navigateToHostingScreen(
    BuildContext context,
    GetConnectedDatum website,
  ) {
    final domain = (website.domainName ?? website.domainUrl ?? 'N/A')
        .toLowerCase();

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => HostingScreen(domain: domain)),
    );
  }

  void _showMTNModal(BuildContext context, GetConnectedDatum website) {
    final _amountController = TextEditingController();
    final domain = (website.domainName ?? website.domainUrl ?? 'N/A')
        .toLowerCase();

    // Load current unit data for this domain
    _loadCurrentUnit(domain);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            double amount = double.tryParse(_amountController.text) ?? 0;
            final double rate = data?.data?.shareCountRate?.toDouble() ?? 1.0;
            final int currentUnits = data?.data?.currentUnit ?? 0;
            double units = amount > 0 ? amount / rate : 0;

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              title: Text(
                'Buy MTN Share Count',
                style: TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              content: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.6,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color:
                              AppColors.cardBackground ?? Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Current Units:'),
                                Text(
                                  '$currentUnits Units',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Rate:'),
                                Text(
                                  '1 Unit = ₦${rate.toStringAsFixed(2)}',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Domain:'),
                                Flexible(
                                  child: Text(
                                    domain,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                    textAlign: TextAlign.right,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            Divider(height: 30),
                            TextField(
                              controller: _amountController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Amount to Pay (₦)',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              onChanged: (value) => setState(() {}),
                            ),
                            SizedBox(height: 15),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('You will receive:'),
                                Text(
                                  '${units.toStringAsFixed(2)} Units',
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
                    ],
                  ),
                ),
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
                        onPressed: amount > 0
                            ? () {
                                Navigator.of(context).pop();
                                _handleBuyMTNShares(domain, amount.toInt());
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'Purchase',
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
      },
    );
  }

  Future<void> _handleBuyMTNShares(String domain, int amount) async {
    final request = BuyMtnShareCountRequest(
      process: _processName,
      cmd: "purchase_mtn_share_count",
      domainName: domain.toLowerCase(),
      amount: amount,
    );

    setState(() => isLoadingMTN = true);

    try {
      await ref
          .read(buyMtnShareCountNotifierProvider.notifier)
          .buyMtnShareCount(
            data: request,
            onSuccess: (message) {
              final double rate = data?.data?.shareCountRate?.toDouble() ?? 1.0;
              final double units = amount / rate;
              _showMTNSuccess(context, amount.toDouble(), units, domain);
              // Refresh current unit data
              _loadCurrentUnit(domain);
            },
            onError: (error) {
              _showErrorDialog(
                context,
                'Purchase Failed',
                'Insufficient balance. Please fund your wallet and try again.',
              );
            },
          );
    } catch (e) {
      _showErrorDialog(
        context,
        'Purchase Failed',
        'Insufficient balance. Please fund your wallet and try again.',
      );
    } finally {
      setState(() => isLoadingMTN = false);
    }
  }

  void _showMTNSuccess(
    BuildContext context,
    double amount,
    double units,
    String domain,
  ) {
    showDialog(
      context: context,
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
                'Purchase Successful!',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Text(
                'Successfully purchased ${units.toStringAsFixed(2)} MTN share units for ₦${amount.toStringAsFixed(2)}.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              Container(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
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

  // Helper methods for formatting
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
}
