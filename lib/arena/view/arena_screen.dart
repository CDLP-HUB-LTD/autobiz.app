import 'dart:convert';

import 'package:autobiz_app/core/widgets/top_snack_bar.dart';
import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/const/app_theme.dart';
import 'package:autobiz_app/hosting_screen/presentation/notifier/refresh_data_notifier.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/tickets/views/tickets_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:html/dom.dart' as html_dom;
import 'package:html/parser.dart' as html_parser;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:autobiz_app/website_screen/get_current_unit/presentation/model/get_current_limit_request.dart';
import 'package:autobiz_app/website_screen/get_current_unit/presentation/model/get_current_limit_response.dart';
import 'package:autobiz_app/website_screen/get_current_unit/presentation/repository/get_current_limit_repository.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/model/get_hosting_request.dart';
import 'package:autobiz_app/website_screen/get_hosting/presentation/repository/get_hosting_repository.dart';

import 'arena_video_screen.dart';
import '../presentation/model/arena_request.dart';
import '../presentation/model/arena_response.dart';
import '../presentation/notifier/arena_catalog_notifier.dart';
import '../presentation/notifier/arena_catalog_state.dart';
import '../presentation/notifier/payment_recovery.dart';
import '../presentation/repository/arena_repository.dart';

part 'arena_section_screen.dart';
part 'widgets/arena_catalog.dart';
part 'widgets/arena_purchase_review.dart';
part 'widgets/arena_installment_review.dart';
part 'widgets/arena_installment_plans.dart';
part 'widgets/arena_description.dart';
part 'widgets/arena_form.dart';
part 'widgets/arena_services.dart';
part 'widgets/arena_hosting_review.dart';
part 'widgets/arena_style.dart';

String _money(Object? amount) {
  final value = arenaNumber(amount);
  return value == null ? '—' : NumberFormat.currency(symbol: '₦').format(value);
}

class ArenaScreen extends ConsumerStatefulWidget {
  const ArenaScreen({super.key, required this.domain, this.initialSection});
  final String domain;
  final String? initialSection;

  @override
  ConsumerState<ArenaScreen> createState() => _ArenaScreenState();
}

class _ArenaScreenState extends ConsumerState<ArenaScreen> {
  Future<void> _refresh() => ref
      .refresh(arenaSummaryProvider(widget.domain).future)
      .then<void>((_) {}, onError: (Object _) {});

  late String? _selectedSection = widget.initialSection;

  @override
  Widget build(BuildContext context) {
    final result = ref.watch(arenaSummaryProvider(widget.domain));
    return _scaffold(
      context,
      title: 'Autobiz Arena',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _marketplaceHeader(result.valueOrNull?.data),
          Expanded(
            child: result.when(
              skipError: true,
              loading: () => const _ArenaLoading(),
              error: (error, _) => _ArenaError(error: error, retry: _refresh),
              data: (reply) => _marketplaceBody(reply.data),
            ),
          ),
        ],
      ),
    );
  }

  Widget _marketplaceHeader(ArenaData? summary) {
    final balance =
        summary?['wallet_balance_display'] ?? summary?['wallet_balance'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [AppColors.indigoInk, AppColors.secondary],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 17,
                backgroundColor: Colors.white12,
                foregroundColor: Colors.white,
                child: Icon(Icons.storefront_outlined, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.domain,
                      style: _headingStyle.copyWith(color: Colors.white),
                    ),
                    if (balance != null)
                      Text(
                        'Wallet balance: ${summary?['wallet_balance_display'] ?? _money(balance)}',
                        style: _detailStyle.copyWith(
                          color: AppColors.primarySoft,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _marketplaceBody(ArenaData summary) {
    final available = {
      for (final section in arenaRows(summary['sections']))
        arenaText(section['key']): section,
    };
    final sections = [
      for (final key in _sectionIcons.keys)
        if (available.containsKey(key)) key,
    ];
    final browsable = sections.where((key) => key != 'tickets');
    final selected = browsable.contains(_selectedSection)
        ? _selectedSection
        : browsable.firstOrNull;

    Widget navigation(bool enabled) => _ArenaTabs(
      key: const PageStorageKey('arena-marketplace-sections'),
      labels: [for (final key in sections) _sectionLabel(key, available[key]!)],
      icons: [for (final key in sections) _sectionIcons[key]!],
      selectedIndex: sections.indexOf(selected ?? ''),
      onSelected: !enabled
          ? null
          : (index) {
              final key = sections[index];
              if (key == 'tickets') {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const TicketsScreen(),
                  ),
                );
              } else if (selected != key) {
                setState(() => _selectedSection = key);
              }
            },
    );

    if (selected != null) {
      return _ArenaSection(
        key: ValueKey((widget.domain, selected)),
        domain: widget.domain,
        section: selected,
        title: selected == 'features'
            ? 'Platform Features'
            : _sectionLabel(selected, available[selected]!),
        summary: summary,
        navigation: navigation,
        onViewPlans:
            selected != 'pay_small_small' &&
                available.containsKey('pay_small_small')
            ? () => setState(() => _selectedSection = 'pay_small_small')
            : null,
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          if (sections.isEmpty)
            const ListTile(title: Text('No Arena services are available.'))
          else
            navigation(true),
        ],
      ),
    );
  }

  String _sectionLabel(String key, ArenaData section) => switch (key) {
    'deals_bundles' => 'Deals and Bundles',
    'book_session' => 'Book a Session',
    _ => _firstText([section['label'], _humanize(key)]),
  };
}

const _sectionIcons = <String, IconData>{
  'features': Icons.extension_outlined,
  'vendors': Icons.storefront_outlined,
  'mtn_share_count': Icons.sim_card_outlined,
  'mobile_apps': Icons.phone_android,
  'deals_bundles': Icons.local_offer_outlined,
  'book_session': Icons.calendar_month_outlined,
  'feature_trials': Icons.science_outlined,
  'hosting': Icons.storage,
  'deployment_maintenance': Icons.build_outlined,
  'purchase_history': Icons.receipt_long_outlined,
  'pay_small_small': Icons.payments_outlined,
  'tickets': Icons.support_agent,
};

class _ArenaError extends StatelessWidget {
  const _ArenaError({required this.error, required this.retry});
  final Object error;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 52),
          const SizedBox(height: 12),
          Text(
            error is ArenaException
                ? error.toString()
                : 'Could not load Arena.',
            textAlign: TextAlign.center,
            style: _headingStyle,
          ),
          const SizedBox(height: 12),
          FilledButton(
            style: _arenaButtonStyle,
            onPressed: retry,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}
