// ignore_for_file: unused_element, unnecessary_to_list_in_spreads, use_build_context_synchronously, sized_box_for_whitespace, no_leading_underscores_for_local_identifiers, deprecated_member_use

import 'package:autobiz_app/arena/view/arena_screen.dart';
import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/const/app_theme.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/deploy_backend/presentation/model/deploy_backened_request.dart';
import 'package:autobiz_app/website_screen/deploy_backend/presentation/notifier/deploy_backened_notifier.dart';
import 'package:autobiz_app/website_screen/deploy_frontend/presentation/model/deploy_frontend_request.dart';
import 'package:autobiz_app/website_screen/deploy_frontend/presentation/notifier/deploy_frontend_notifier.dart';
import 'package:autobiz_app/website_screen/presentation/model/get_connected_website_response.dart';
import 'package:autobiz_app/website_screen/presentation/notifier/get_connected_website_notifier.dart';
import 'package:autobiz_app/website_screen/presentation/notifier/get_connected_website_state.dart';
import 'package:autobiz_app/website_screen/view/public_website_screen.dart';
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

  String? _frontendDeploymentDomain;
  String? _backendDeploymentDomain;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterWebsites(String query) {
    setState(() => _searchQuery = query.trim().toLowerCase());
  }

  void _clearSearch() {
    _searchController.clear();
    _filterWebsites('');
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadWebsites();
    });
  }

  Future<void> _loadWebsites() => ref
      .read(getConnectedWebsiteNotifierProvider.notifier)
      .getConnectedWebsite();

  @override
  Widget build(BuildContext context) {
    final websiteState = ref.watch(getConnectedWebsiteNotifierProvider);
    ref.watch(deployFrontendNotifierProvider);
    ref.watch(deployBackendNotifierProvider);

    final websites = websiteState.getConnectedWebsiteResponse?.data ?? [];
    final displayWebsites = _searchQuery.isEmpty
        ? websites
        : websites.where((website) {
            return [website.domainName, website.domainUrl, website.status].any(
              (value) => value?.toLowerCase().contains(_searchQuery) ?? false,
            );
          }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Websites'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: AppColors.textPrimary),
            tooltip: 'Website information',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PublicWebsiteScreen(),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _searchQuery.isEmpty
                      ? '${websites.length} connected websites'
                      : '${displayWebsites.length} of ${websites.length} websites',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search websites',
                    isDense: true,
                    prefixIcon: const Icon(Icons.search_rounded),
                    fillColor: Colors.white,
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            tooltip: 'Clear search',
                            onPressed: _clearSearch,
                          ),
                  ),
                  onChanged: _filterWebsites,
                ),
              ],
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
          Expanded(child: _buildBody(websiteState, displayWebsites)),
        ],
      ),
    );
  }

  Widget _buildWebsitesList(List<GetConnectedDatum> websitesToDisplay) {
    return RefreshIndicator(
      onRefresh: _loadWebsites,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 1000
              ? 3
              : constraints.maxWidth >= 680
              ? 2
              : 1;
          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: (websitesToDisplay.length + columns - 1) ~/ columns,
            itemBuilder: (context, rowIndex) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var column = 0; column < columns; column++) ...[
                    if (column > 0) const SizedBox(width: 14),
                    Expanded(
                      child:
                          rowIndex * columns + column < websitesToDisplay.length
                          ? _buildWebsiteCard(
                              context,
                              websitesToDisplay[rowIndex * columns + column],
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(
    GetConnectedWebsiteState websiteState,
    List<GetConnectedDatum> displayWebsites,
  ) {
    if (websiteState.getConnectedWebsiteState.isLoading) {
      return _buildLoadingState();
    }

    if (websiteState.errorMessage != null) {
      return _buildErrorState(websiteState.errorMessage!);
    }

    final response = websiteState.getConnectedWebsiteResponse;
    if (websiteState.getConnectedWebsiteState != LoadState.idle ||
        response?.data?.isNotEmpty != true) {
      return _buildEmptyState(response?.serverMessage);
    }
    return _buildWebsitesList(displayWebsites);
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
    final domain = _siteDomain(website);
    final name = website.domainName?.trim();
    final title = domain ?? (name?.isNotEmpty == true ? name! : 'Website');
    final status = website.status?.trim();
    final isActive = status?.toLowerCase() == 'active';

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.primarySoft,
                  foregroundColor: AppColors.primary,
                  child: Icon(Icons.language_outlined, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                if (status?.isNotEmpty == true)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 96),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: isActive
                            ? const Color(0xFFD1FAE5)
                            : const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        child: Text(
                          status!,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: isActive
                                    ? const Color(0xFF065F46)
                                    : const Color(0xFF991B1B),
                              ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _deploymentButton(
                        'Deploy Frontend',
                        domain,
                        _frontendDeploymentDomain,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _deploymentButton(
                        'Deploy Backend',
                        domain,
                        _backendDeploymentDomain,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: autobizCompactActionStyle,
                        onPressed: domain == null
                            ? null
                            : () => _openArenaService(website, 'features'),
                        child: const Text('Market Place'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        style: autobizCompactActionStyle,
                        onPressed: domain == null
                            ? null
                            : () => _openArenaService(website, 'hosting'),
                        child: const Text(
                          'Manage Hosting',
                          textAlign: TextAlign.center,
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
    );
  }

  Widget _deploymentButton(
    String label,
    String? domain,
    String? pendingDomain,
  ) {
    final isLoading = pendingDomain != null && pendingDomain == domain;
    return OutlinedButton(
      style: autobizCompactActionStyle,
      onPressed: pendingDomain != null || domain == null
          ? null
          : () => _confirmDeployment(label, domain),
      child: isLoading
          ? SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                semanticsLabel: '$label in progress for $domain',
              ),
            )
          : Text(label, textAlign: TextAlign.center),
    );
  }

  String? _siteDomain(GetConnectedDatum website) {
    for (final value in [website.domainUrl, website.domainName]) {
      final input = value?.trim();
      if (input == null || input.isEmpty) continue;
      final uri = Uri.tryParse(
        input.contains('://') ? input : 'https://$input',
      );
      final host = uri?.host.toLowerCase();
      if (host != null && host.contains('.')) {
        return host.endsWith('.') ? host.substring(0, host.length - 1) : host;
      }
    }
    return null;
  }

  Future<void> _confirmDeployment(String action, String domain) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(action),
        content: Text('Start this deployment for $domain?'),
        actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
        buttonPadding: const EdgeInsets.symmetric(horizontal: 4),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Deploy'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    if (action == 'Deploy Frontend' && _frontendDeploymentDomain == null) {
      await _handleDeployFrontend(domain);
    } else if (action == 'Deploy Backend' && _backendDeploymentDomain == null) {
      await _handleDeployBackend(domain);
    }
  }

  Future<void> _handleDeployFrontend(String domain) async {
    final request = DeployFrontendRequest(
      process: _processName,
      cmd: "deploy_frontend",
      domainName: domain.toLowerCase(),
    );

    setState(() => _frontendDeploymentDomain = domain);

    try {
      await ref
          .read(deployFrontendNotifierProvider.notifier)
          .deployFrontend(
            data: request,
            onSuccess: (success) {
              if (!mounted) return;
              _showDeploymentResult('Frontend', domain, success);
            },
            onError: (error) {
              if (!mounted) return;
              _showErrorDialog(
                context,
                'Deployment Failed',
                error.replaceFirst('Exception: ', ''),
              );
            },
          );
    } catch (_) {
      if (!mounted) return;
      _showErrorDialog(
        context,
        'Deployment Failed',
        'An error occurred. Please try again.',
      );
    } finally {
      if (mounted) setState(() => _frontendDeploymentDomain = null);
    }
  }

  Future<void> _handleDeployBackend(String domain) async {
    final request = DeployBackendRequest(
      process: _processName,
      cmd: "deploy_backend",
      domainName: domain.toLowerCase(),
    );

    setState(() => _backendDeploymentDomain = domain);

    try {
      await ref
          .read(deployBackendNotifierProvider.notifier)
          .deployBackend(
            data: request,
            onSuccess: (success) {
              if (!mounted) return;
              _showDeploymentResult('Backend', domain, success);
            },
            onError: (error) {
              if (!mounted) return;
              _showErrorDialog(
                context,
                'Deployment Failed',
                error.replaceFirst('Exception: ', ''),
              );
            },
          );
    } catch (_) {
      if (!mounted) return;
      _showErrorDialog(
        context,
        'Deployment Failed',
        'An error occurred. Please try again.',
      );
    } finally {
      if (mounted) setState(() => _backendDeploymentDomain = null);
    }
  }

  void _showDeploymentResult(String component, String domain, String message) {
    if (RegExp(
      r'\b(failed|failure|unsuccessful|invalid domain|error|denied)\b',
      caseSensitive: false,
    ).hasMatch(message)) {
      _showErrorDialog(context, '$component deployment failed', message);
      return;
    }
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text('$component deployment'),
        content: Text('$domain\n\n$message'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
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

  void _openArenaService(GetConnectedDatum website, String section) {
    final domain = _siteDomain(website);
    if (domain == null) {
      _showErrorDialog(
        context,
        'Website unavailable',
        'This website has no domain.',
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ArenaScreen(domain: domain, initialSection: section),
      ),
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
