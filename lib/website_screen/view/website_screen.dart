// ignore_for_file: unused_element, unnecessary_to_list_in_spreads, use_build_context_synchronously, sized_box_for_whitespace, no_leading_underscores_for_local_identifiers, deprecated_member_use

import 'package:autobiz_app/arena/view/arena_screen.dart';
import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/deploy_backend/presentation/model/deploy_backened_request.dart';
import 'package:autobiz_app/website_screen/deploy_backend/presentation/notifier/deploy_backened_notifier.dart';
import 'package:autobiz_app/website_screen/deploy_frontend/presentation/model/deploy_frontend_request.dart';
import 'package:autobiz_app/website_screen/deploy_frontend/presentation/notifier/deploy_frontend_notifier.dart';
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
    setState(() {
      _searchQuery = query.trim().toLowerCase();
      _expanded = null;
    });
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

  String? _expanded;
  String? _status;
  bool _alphabetical = false;

  String _statusOf(GetConnectedDatum site) {
    final value = site.status?.trim().toLowerCase();
    return value == null || value.isEmpty
        ? 'Unknown'
        : value[0].toUpperCase() + value.substring(1);
  }

  String _title(GetConnectedDatum site) {
    final name = site.domainName?.trim();
    return _siteDomain(site) ??
        (name == null || name.isEmpty ? 'Website' : name);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(getConnectedWebsiteNotifierProvider);
    ref.watch(deployFrontendNotifierProvider);
    ref.watch(deployBackendNotifierProvider);
    final sites =
        state.getConnectedWebsiteResponse?.data ?? const <GetConnectedDatum>[];
    final statuses = sites.map(_statusOf).toSet().toList()..sort();
    final visible = sites.where((site) {
      if (_status != null && _statusOf(site) != _status) return false;
      return _searchQuery.isEmpty ||
          [site.domainName, site.domainUrl, _statusOf(site)].any(
            (value) => value?.toLowerCase().contains(_searchQuery) ?? false,
          );
    }).toList();
    if (_alphabetical) {
      visible.sort(
        (a, b) => _title(a).toLowerCase().compareTo(_title(b).toLowerCase()),
      );
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            const Flexible(child: Text('Websites')),
            if (sites.isNotEmpty) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.brandWash,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  '${sites.length}',
                  semanticsLabel: '${sites.length} connected websites',
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search websites',
                        isDense: true,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchQuery.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close_rounded),
                                tooltip: 'Clear search',
                                onPressed: _clearSearch,
                              ),
                      ),
                      onChanged: _filterWebsites,
                    ),
                  ),
                  const SizedBox(width: 10),
                  PopupMenuButton<String>(
                    tooltip: 'Filter by status',
                    enabled: statuses.isNotEmpty || _status != null,
                    position: PopupMenuPosition.under,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    onSelected: (value) => setState(() {
                      _status = value.isEmpty ? null : value;
                      _expanded = null;
                    }),
                    itemBuilder: (_) => [
                      for (final status in ['', ...statuses])
                        CheckedPopupMenuItem(
                          value: status,
                          checked: (_status ?? '') == status,
                          child: Text(status.isEmpty ? 'All statuses' : status),
                        ),
                    ],
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: _status == null ? AppColors.ink : AppColors.link,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (sites.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 12, 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _status == null && _searchQuery.isEmpty
                            ? 'Connected sites'
                            : '${visible.length} of ${sites.length} · ${_status ?? "All statuses"}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() {
                        _alphabetical = !_alphabetical;
                        _expanded = null;
                      }),
                      icon: Icon(
                        _alphabetical
                            ? Icons.undo_rounded
                            : Icons.sort_by_alpha_rounded,
                        size: 17,
                      ),
                      label: Text(
                        _alphabetical ? 'Original order' : 'Sort A–Z',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(child: _buildBody(state, visible)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    GetConnectedWebsiteState state,
    List<GetConnectedDatum> sites,
  ) {
    if (state.getConnectedWebsiteState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = state.errorMessage;
    final empty = state.getConnectedWebsiteResponse?.data?.isNotEmpty != true;
    if (error != null || sites.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                error != null
                    ? Icons.cloud_off_outlined
                    : empty
                    ? Icons.language
                    : Icons.search_off_rounded,
                color: AppColors.link,
                size: 36,
              ),
              const SizedBox(height: 12),
              Text(
                error != null
                    ? 'Could not load websites'
                    : empty
                    ? 'No connected websites'
                    : 'No matching websites',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (error != null) Text(error, textAlign: TextAlign.center),
              TextButton(
                onPressed: error != null || empty
                    ? _loadWebsites
                    : () {
                        _status = null;
                        _clearSearch();
                      },
                child: Text(error != null || empty ? 'Retry' : 'Clear filters'),
              ),
            ],
          ),
        ),
      );
    }
    return _buildWebsitesList(sites);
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
            key: ValueKey((_status, _searchQuery, _alphabetical)),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 24),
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

  Widget _buildWebsiteCard(BuildContext context, GetConnectedDatum website) {
    final domain = _siteDomain(website);
    final title = _title(website);
    final status = _statusOf(website);
    final expanded = domain != null && _expanded == domain;
    final pending =
        domain != null &&
        (domain == _frontendDeploymentDomain ||
            domain == _backendDeploymentDomain);
    final color = switch (status) {
      'Active' => AppColors.success,
      'Inactive' || 'Suspended' => AppColors.error,
      'Pending' => const Color(0xFF925100),
      _ => AppColors.textSecondary,
    };
    return Builder(
      builder: (tileContext) => Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(19),
          side: BorderSide(
            color: expanded
                ? AppColors.violet.withAlpha(135)
                : AppColors.ink.withAlpha(24),
          ),
        ),
        child: Column(
          children: [
            Semantics(
              expanded: domain == null ? null : expanded,
              child: InkWell(
                onTap: domain == null
                    ? null
                    : () {
                        FocusScope.of(context).unfocus();
                        setState(() => _expanded = expanded ? null : domain);
                        if (!expanded) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (tileContext.mounted) {
                              Scrollable.ensureVisible(
                                tileContext,
                                duration: const Duration(milliseconds: 220),
                                alignmentPolicy: ScrollPositionAlignmentPolicy
                                    .keepVisibleAtEnd,
                              );
                            }
                          });
                        }
                      },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      _SiteMark(title),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 16,
                                letterSpacing: -0.35,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                if (pending)
                                  const SizedBox.square(
                                    dimension: 12,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      semanticsLabel: 'Deployment in progress',
                                    ),
                                  )
                                else
                                  Icon(
                                    Icons.circle,
                                    size: 8,
                                    color: domain == null
                                        ? AppColors.textSecondary
                                        : color,
                                  ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    domain == null
                                        ? 'Domain unavailable'
                                        : pending
                                        ? 'Deploying…'
                                        : status,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: domain == null
                                          ? AppColors.textSecondary
                                          : pending
                                          ? AppColors.link
                                          : color,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (domain != null)
                        AnimatedRotation(
                          turns: expanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 180),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: expanded
                                ? AppColors.link
                                : AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (expanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final stack =
                        constraints.maxWidth < 280 ||
                        MediaQuery.textScalerOf(context).scale(14) > 16;
                    final width = stack
                        ? constraints.maxWidth
                        : (constraints.maxWidth - 8) / 2;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final (label, section, icon) in const [
                              (
                                'Marketplace',
                                'features',
                                Icons.storefront_outlined,
                              ),
                              ('Hosting', 'hosting', Icons.dns_outlined),
                            ])
                              SizedBox(
                                width: width,
                                child: FilledButton.tonalIcon(
                                  onPressed: () =>
                                      _openArenaService(website, section),
                                  style: FilledButton.styleFrom(
                                    foregroundColor: section == 'features'
                                        ? AppColors.link
                                        : const Color(0xFF006C78),
                                    backgroundColor: section == 'features'
                                        ? AppColors.primarySoft
                                        : const Color(0xFFE1F5F6),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: Icon(icon, size: 18),
                                  label: Text(
                                    label,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Divider(height: 1),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final (label, busy) in [
                              ('Deploy Frontend', _frontendDeploymentDomain),
                              ('Deploy Backend', _backendDeploymentDomain),
                            ])
                              SizedBox(
                                width: width,
                                child: TextButton(
                                  onPressed: busy != null
                                      ? null
                                      : () => _confirmDeployment(label, domain),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.ink,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                  ),
                                  child: Text(
                                    label,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      ),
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
        scrollable: true,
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
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        icon: const Icon(Icons.error_outline_rounded, color: AppColors.error),
        title: Text(title),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('OK'),
          ),
        ],
      ),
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
}

class _SiteMark extends StatelessWidget {
  const _SiteMark(this.title);

  final String title;
  static const _palette = [
    (Color(0xFFE1F5F6), Color(0xFF006C78)),
    (AppColors.primarySoft, AppColors.link),
    (Color(0xFFFFEBF8), Color(0xFF97306C)),
    (Color(0xFFE6EEFF), Color(0xFF345AA2)),
  ];

  @override
  Widget build(BuildContext context) {
    final label = title.replaceFirst(RegExp(r'^www\.'), '');
    final index =
        label.codeUnits.fold<int>(0, (sum, c) => sum + c) % _palette.length;
    final (background, foreground) = _palette[index];
    return ExcludeSemantics(
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: FittedBox(
          child: Text(
            label.characters.first.toUpperCase(),
            style: TextStyle(
              color: foreground,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
