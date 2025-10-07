// ignore_for_file: unused_element, unnecessary_to_list_in_spreads, use_build_context_synchronously, sized_box_for_whitespace, no_leading_underscores_for_local_identifiers, deprecated_member_use

import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/dashboard_screen/view/dashboard_screen.dart';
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

  // Add these new search variables
  final TextEditingController _searchController = TextEditingController();
  List<GetConnectedDatum> _filteredWebsites = [];
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Add this search method
  void _filterWebsites(String query, List<GetConnectedDatum> allWebsites) {
    setState(() {
      _searchQuery = query.toLowerCase();
      if (_searchQuery.isEmpty) {
        _filteredWebsites = allWebsites;
      } else {
        _filteredWebsites = allWebsites.where((website) {
          final domainName = (website.domainName ?? '').toLowerCase();
          final domainUrl = (website.domainUrl ?? '').toLowerCase();
          final status = (website.status ?? '').toLowerCase();

          return domainName.contains(_searchQuery) ||
              domainUrl.contains(_searchQuery) ||
              status.contains(_searchQuery);
        }).toList();
      }
    });
  }

  // Add this clear search method
  void _clearSearch(List<GetConnectedDatum> allWebsites) {
    _searchController.clear();
    _filterWebsites('', allWebsites);
  }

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

    // Get websites count for display
    final websites = websiteState.getConnectedWebsiteResponse?.data ?? [];

    // Initialize filtered websites if empty
    if (_filteredWebsites.isEmpty &&
        websites.isNotEmpty &&
        _searchQuery.isEmpty) {
      _filteredWebsites = websites;
    }

    // Use filtered websites for display
    final displayWebsites = _searchQuery.isEmpty ? websites : _filteredWebsites;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const DashboardScreen()),
            );
          },
        ),
        title: Text(
          'Connected Websites',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: MediaQuery.of(context).size.width * 0.045,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Website Count Display - Updated to show search results
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.of(context).size.width * 0.04,
              vertical: MediaQuery.of(context).size.height * 0.015,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _searchQuery.isEmpty
                      ? '${websites.length} Connected Website${websites.length != 1 ? 's' : ''}'
                      : '${displayWebsites.length} of ${websites.length} Website${websites.length != 1 ? 's' : ''}',
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width * 0.04,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (_searchQuery.isNotEmpty)
                  Text(
                    'Filtered',
                    style: TextStyle(
                      fontSize: MediaQuery.of(context).size.width * 0.035,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),

          // Search bar container - Updated with functionality
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by domain name, URL, or status...',
                hintStyle: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        onPressed: () => _clearSearch(websites),
                        tooltip: 'Clear search',
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
              onChanged: (value) => _filterWebsites(value, websites),
            ),
          ),

          // Show no results message when search returns empty
          if (_searchQuery.isNotEmpty && displayWebsites.isEmpty)
            Container(
              width: double.infinity,
              margin: EdgeInsets.symmetric(
                horizontal: MediaQuery.of(context).size.width * 0.04,
              ),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.primary, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'No websites found matching "$_searchQuery"',
                      style: TextStyle(
                        fontSize: MediaQuery.of(context).size.width * 0.035,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Main body content
          Expanded(child: _buildBody(websiteState)),
        ],
      ),
    );
  }

  // Update your _buildWebsitesList method to use filtered results
  Widget _buildWebsitesList(GetConnectedWebsiteResponse? response) {
    final allWebsites = response?.data ?? [];

    // Use filtered websites when searching, otherwise use all websites
    final websitesToDisplay = _searchQuery.isNotEmpty
        ? _filteredWebsites
        : allWebsites;

    if (allWebsites.isEmpty) {
      return _buildEmptyState(response?.serverMessage);
    }

    return RefreshIndicator(
      onRefresh: () async {
        _loadWebsites();
      },
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.of(context).size.width * 0.04,
          vertical: MediaQuery.of(context).size.height * 0.02,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...websitesToDisplay
                .map(
                  (website) => Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).size.height * 0.015,
                    ),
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
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.of(context).size.width * 0.1,
          vertical: MediaQuery.of(context).size.height * 0.05,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.15,
              height: MediaQuery.of(context).size.width * 0.15,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                strokeWidth: 3,
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.02),
            Text(
              'Loading your websites...',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: MediaQuery.of(context).size.width * 0.035,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.85,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.of(context).size.width * 0.05,
          vertical: MediaQuery.of(context).size.height * 0.03,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: MediaQuery.of(context).size.width * 0.16,
              color: AppColors.error,
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.02),
            Text(
              'Failed to load websites',
              style: TextStyle(
                fontSize: MediaQuery.of(context).size.width * 0.045,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.01),
            Text(
              error,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: MediaQuery.of(context).size.width * 0.035,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.03),
            Container(
              width: MediaQuery.of(context).size.width * 0.5,
              height: MediaQuery.of(context).size.height * 0.06,
              child: ElevatedButton(
                onPressed: () {
                  _loadWebsites();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Retry',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: MediaQuery.of(context).size.width * 0.035,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState([String? message]) {
    return Center(
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.85,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.of(context).size.width * 0.05,
          vertical: MediaQuery.of(context).size.height * 0.03,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.language_outlined,
              size: MediaQuery.of(context).size.width * 0.16,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.02),
            Text(
              'No Connected Websites',
              style: TextStyle(
                fontSize: MediaQuery.of(context).size.width * 0.045,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.01),
            Text(
              message ??
                  'You haven\'t connected any websites yet. Add your first website to get started.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: MediaQuery.of(context).size.width * 0.035,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWebsiteCard(BuildContext context, GetConnectedDatum website) {
    return Container(
      constraints: BoxConstraints(
        minHeight: MediaQuery.of(context).size.height * 0.1,
        maxWidth: MediaQuery.of(context).size.width * 0.95,
      ),
      padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.035),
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
                        fontSize: MediaQuery.of(context).size.width * 0.04,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.005,
                    ),
                    if (website.domainUrl != null &&
                        website.domainUrl!.isNotEmpty)
                      Text(
                        website.domainUrl!,
                        style: TextStyle(
                          fontSize: MediaQuery.of(context).size.width * 0.03,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.of(context).size.width * 0.02,
                  vertical: MediaQuery.of(context).size.height * 0.005,
                ),
                decoration: BoxDecoration(
                  color: website.status == 'active'
                      ? Color(0xFFD1FAE5)
                      : Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  website.status?.toUpperCase() ?? 'N/A',
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width * 0.03,
                    fontWeight: FontWeight.w500,
                    color: website.status == 'active'
                        ? Color(0xFF065F46)
                        : Color(0xFF991B1B),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: MediaQuery.of(context).size.height * 0.015),

          // Action Buttons - Responsive Grid
          LayoutBuilder(
            builder: (context, constraints) {
              double screenWidth = MediaQuery.of(context).size.width;
              // Determine number of columns based on screen width
              int crossAxisCount = screenWidth < 300 ? 1 : 2;
              double childAspectRatio = screenWidth < 300 ? 4 : 3;

              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                mainAxisSpacing: MediaQuery.of(context).size.height * 0.01,
                crossAxisSpacing: MediaQuery.of(context).size.width * 0.025,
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
                            website.domainUrl ?? 'N/A',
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
                            website.domainUrl ?? 'N/A',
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
    return Container(
      constraints: BoxConstraints(
        minHeight: MediaQuery.of(context).size.height * 0.05,
      ),
      child: ElevatedButton(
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
          padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.of(context).size.width * 0.02,
            vertical: MediaQuery.of(context).size.height * 0.01,
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: MediaQuery.of(context).size.width * 0.05,
                height: MediaQuery.of(context).size.width * 0.05,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                text,
                style: TextStyle(
                  fontSize: MediaQuery.of(context).size.width * 0.03,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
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
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: MediaQuery.of(context).size.width * 0.045,
            ),
            textAlign: TextAlign.center,
          ),
          content: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.3,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Are you sure you want to ${action.toLowerCase()} ',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: MediaQuery.of(context).size.width * 0.035,
                    ),
                  ),
                  if (website.id != null) ...[
                    SizedBox(height: MediaQuery.of(context).size.height * 0.01),
                    Text(
                      '',
                      style: TextStyle(
                        fontSize: MediaQuery.of(context).size.width * 0.03,
                        color: AppColors.textSecondary,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.05,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        side: BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: MediaQuery.of(context).size.width * 0.035,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: MediaQuery.of(context).size.width * 0.025),
                Expanded(
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.05,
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
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: MediaQuery.of(context).size.width * 0.035,
                        ),
                      ),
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
              _showActionSuccess(
                context,
                'Frontend Deployment',
                domain,
                success,
              );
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
              _showActionSuccess(
                context,
                'Backend Deployment',
                domain,
                success,
              );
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

  void _showActionSuccess(
    BuildContext context,
    String action,
    String domain,
    String $ServerMessage,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          content: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.4,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.025),
                Icon(
                  Icons.info, // or any other icon you prefer
                  size: MediaQuery.of(context).size.width * 0.045,
                  color: AppColors.textPrimary,
                ),

                SizedBox(height: MediaQuery.of(context).size.height * 0.015),
                Text(
                  $ServerMessage,
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width * 0.035,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: MediaQuery.of(context).size.height * 0.025),
                Container(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.05,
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
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: MediaQuery.of(context).size.width * 0.035,
                      ),
                    ),
                  ),
                ),
              ],
            ),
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
              fontSize: MediaQuery.of(context).size.width * 0.045,
            ),
            textAlign: TextAlign.center,
          ),
          content: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.3,
            ),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: MediaQuery.of(context).size.width * 0.035,
              ),
            ),
          ),
          actions: [
            Container(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * 0.05,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'OK',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: MediaQuery.of(context).size.width * 0.035,
                  ),
                ),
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
            final double? rate = data?.data?.shareCountRate?.toDouble();

            final currentUnits = data?.data?.currentUnit ?? 0;
            double units = amount > 0 ? amount / rate! : 0;

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              title: Text(
                'Buy MTN Share Count',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: MediaQuery.of(context).size.width * 0.045,
                ),
                textAlign: TextAlign.center,
              ),
              content: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.6,
                  maxWidth: MediaQuery.of(context).size.width * 0.9,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.all(
                          MediaQuery.of(context).size.width * 0.035,
                        ),
                        decoration: BoxDecoration(
                          color:
                              AppColors.cardBackground ?? Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            // Fixed Current Units Row
                            Row(
                              children: [
                                Text(
                                  'Current Units:',
                                  style: TextStyle(
                                    fontSize:
                                        MediaQuery.of(context).size.width *
                                        0.035,
                                  ),
                                ),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.02,
                                ),
                                Expanded(
                                  child: Text(
                                    '$currentUnits Units',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize:
                                          MediaQuery.of(context).size.width *
                                          0.035,
                                    ),
                                    textAlign: TextAlign.right,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height:
                                  MediaQuery.of(context).size.height * 0.015,
                            ),

                            // Fixed Rate Row
                            Row(
                              children: [
                                Text(
                                  '1 Unit = ',
                                  style: TextStyle(
                                    fontSize:
                                        MediaQuery.of(context).size.width *
                                        0.035,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    '₦${rate?.toStringAsFixed(2) ?? '0.00'}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textSecondary,
                                      fontSize:
                                          MediaQuery.of(context).size.width *
                                          0.035,
                                    ),
                                    textAlign: TextAlign.right,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(
                              height:
                                  MediaQuery.of(context).size.height * 0.015,
                            ),

                            // Fixed Domain Row
                            Row(
                              children: [
                                Text(
                                  'Domain:',
                                  style: TextStyle(
                                    fontSize:
                                        MediaQuery.of(context).size.width *
                                        0.035,
                                  ),
                                ),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.02,
                                ),
                                Expanded(
                                  child: Text(
                                    domain,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                      fontSize:
                                          MediaQuery.of(context).size.width *
                                          0.035,
                                    ),
                                    textAlign: TextAlign.right,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                  ),
                                ),
                              ],
                            ),

                            Divider(
                              height: MediaQuery.of(context).size.height * 0.04,
                            ),

                            // Amount Input Field
                            Container(
                              constraints: BoxConstraints(
                                minHeight:
                                    MediaQuery.of(context).size.height * 0.06,
                              ),
                              child: TextField(
                                controller: _amountController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Amount to Pay (₦)',
                                  labelStyle: TextStyle(
                                    fontSize:
                                        MediaQuery.of(context).size.width *
                                        0.035,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal:
                                        MediaQuery.of(context).size.width *
                                        0.03,
                                    vertical:
                                        MediaQuery.of(context).size.height *
                                        0.01,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize:
                                      MediaQuery.of(context).size.width * 0.04,
                                ),
                                onChanged: (value) => setState(() {}),
                              ),
                            ),

                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.02,
                            ),

                            // Fixed Units to Receive Row
                            Row(
                              children: [
                                Text(
                                  'You will receive:',
                                  style: TextStyle(
                                    fontSize:
                                        MediaQuery.of(context).size.width *
                                        0.035,
                                  ),
                                ),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.02,
                                ),
                                Expanded(
                                  child: Text(
                                    '${units.toStringAsFixed(2)} Units',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.success,
                                      fontSize:
                                          MediaQuery.of(context).size.width *
                                          0.035,
                                    ),
                                    textAlign: TextAlign.right,
                                    overflow: TextOverflow.ellipsis,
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
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.05,
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            side: BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.035,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: MediaQuery.of(context).size.width * 0.025),
                    Expanded(
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.05,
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
                            style: TextStyle(
                              color: Colors.white,
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.035,
                            ),
                          ),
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
          content: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.4,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: MediaQuery.of(context).size.width * 0.15,
                  height: MediaQuery.of(context).size.width * 0.15,
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    color: Colors.white,
                    size: MediaQuery.of(context).size.width * 0.075,
                  ),
                ),
                SizedBox(height: MediaQuery.of(context).size.height * 0.025),
                Text(
                  'Purchase Successful!',
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width * 0.045,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: MediaQuery.of(context).size.height * 0.015),
                Text(
                  'Successfully purchased ${units.toStringAsFixed(2)} MTN share units for ₦${amount.toStringAsFixed(2)}.',
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width * 0.035,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: MediaQuery.of(context).size.height * 0.025),
                Container(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.05,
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
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: MediaQuery.of(context).size.width * 0.035,
                      ),
                    ),
                  ),
                ),
              ],
            ),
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
