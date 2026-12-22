part of '../arena_screen.dart';

class _Catalog {
  const _Catalog(
    this.label,
    this.command, {
    this.process = arena,
    this.search,
    this.filter,
    this.defaultFilter = '',
    this.options = const {},
    this.cursor = false,
    this.itemType,
    this.localSearch = false,
  });

  final String label;
  final String command;
  final String process;
  final String? search;
  final String? filter;
  final String defaultFilter;
  final Map<String, String> options;
  final bool cursor;
  final String? itemType;
  final bool localSearch;
}

class _FeatureCatalog extends _Catalog {
  const _FeatureCatalog(String label, String filter)
    : super(
        label,
        'get_features',
        search: 'search',
        filter: 'filter',
        defaultFilter: filter,
        itemType: 'feature',
      );
}

const _catalogs = <String, List<_Catalog>>{
  'features': [
    _FeatureCatalog('Available Paid', 'paid'),
    _FeatureCatalog('Available Free', 'free'),
    _Catalog(
      'Owned',
      'get_owned_features',
      search: 'feature_name',
      filter: 'filter_status',
      options: {'': 'All', 'active': 'Active', 'disabled': 'Disabled'},
    ),
    _FeatureCatalog('All Features', 'all'),
    _FeatureCatalog('Free Trials', 'free_trial'),
    _FeatureCatalog('Coming Soon', 'coming_soon'),
    _FeatureCatalog('With Videos', 'with_videos'),
  ],
  'feature_trials': [
    _Catalog('Available', 'get_trial_options'),
    _Catalog(
      'Trial history',
      'get_trial_history',
      search: 'feature_code',
      filter: 'status',
      options: {
        '': 'All',
        'activating': 'Activating',
        'active': 'Active',
        'expired': 'Expired',
        'converting': 'Converting',
        'converted': 'Converted',
      },
    ),
  ],
  'vendors': [
    _Catalog('Available', 'get_vendors', search: 'search', itemType: 'vendor'),
    _Catalog('Owned', 'get_owned_vendors'),
  ],
  'mobile_apps': [
    _Catalog(
      'Available Apps',
      'get_mobile_apps',
      itemType: 'mobile_app',
      localSearch: true,
    ),
    _Catalog('Owned Apps', 'get_owned_mobile_apps', localSearch: true),
  ],
  'pay_small_small': [
    _Catalog(
      'Plans',
      'get_installment_plans',
      filter: 'status',
      options: {
        '': 'All',
        'pending': 'Pending',
        'active': 'Active',
        'suspended': 'Suspended',
        'completed': 'Completed',
        'cancelled': 'Cancelled',
      },
    ),
  ],
  'purchase_history': [
    _Catalog(
      'History',
      'get_purchase_history',
      search: 'name',
      filter: 'purchase_type',
      options: {'': 'All', 'paid': 'Paid', 'free': 'Free'},
      cursor: true,
    ),
  ],
  'deals_bundles': [
    _Catalog('Deals', 'get_deals', process: arenaDeals),
    _Catalog('Bundles', 'get_bundles', process: arenaDeals),
    _Catalog(
      'Owned offers',
      'get_owned_offers',
      process: arenaDeals,
      search: 'search',
      cursor: true,
    ),
    _Catalog(
      'Request a custom bundle',
      'get_bundle_request_catalog',
      process: arenaDeals,
    ),
    _Catalog('My requests', 'get_bundle_requests', process: arenaDeals),
  ],
  'book_session': [
    _Catalog('Support plan', 'get_overview', process: arenaBooking),
    _Catalog('New request', 'get_overview', process: arenaBooking),
    _Catalog('My bookings', 'get_my_bookings', process: arenaBooking),
  ],
  'hosting': [_Catalog('Hosting', 'get_hosting')],
  'deployment_maintenance': [_Catalog('Plans', 'get_deployment_plans')],
};

String _firstText(Iterable<Object?> values) => values
    .map(arenaText)
    .firstWhere((text) => text.isNotEmpty, orElse: () => '');

String _rowName(ArenaData row) => _firstText([
  row['name'],
  row['item_name'],
  row['feature_name'],
  row['vendor_name'],
  row['app_name'],
  row['bundle_name'],
  row['subject'],
  row['label'],
  row['title'],
  row['item_code'],
  row['feature_code'],
  row['code'],
]);

Uri? _catalogVideoUri(ArenaData row) {
  final uri = Uri.tryParse(arenaText(row['video_link']));
  return uri != null &&
          (uri.scheme == 'https' || uri.scheme == 'http') &&
          uri.host.isNotEmpty
      ? uri
      : null;
}

extension _ArenaCatalogActions on _ArenaSectionState {
  Widget _catalogTile(ArenaData row) {
    final name = _rowName(row);
    final command = _catalog!.command;
    final amount = command == 'get_bundles'
        ? _confirmedTotal(row['payable_total'])
        : row['amount_to_pay'] ??
              row['price'] ??
              row['amount'] ??
              row['amount_paid'];
    final video = _catalogVideoUri(row);
    final description = _firstText([row['description'], row['version_info']]);
    final status = _firstText([
      row['status'],
      row['trial_status'],
      row['type'],
    ]);
    if (command == 'get_installment_plans') {
      return _installmentCard(_InstallmentPlan(row, itemName: name));
    }
    final attachedPlan = arenaMap(row['installment_plan']);
    final plan = attachedPlan.isEmpty
        ? null
        : _InstallmentPlan(attachedPlan, itemName: name);
    final actions = <Widget>[];
    final compact = _usesCompactProductCard(_catalog?.itemType);
    void action(
      String label,
      Future<void> Function() handler, {
      bool primary = false,
      bool outlined = false,
    }) {
      final onPressed = _busy ? null : () => _run(handler);
      final child = FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, maxLines: 1),
      );
      actions.add(
        primary
            ? FilledButton(
                style: _arenaButtonStyle.copyWith(
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 10),
                  ),
                ),
                onPressed: onPressed,
                child: child,
              )
            : outlined
            ? OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(72, 46),
                  shape: const StadiumBorder(),
                  foregroundColor: AppColors.link,
                  side: const BorderSide(color: AppColors.link),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 10,
                  ),
                ),
                onPressed: onPressed,
                child: child,
              )
            : TextButton(onPressed: onPressed, child: child),
      );
    }

    final isFreeTrials =
        command == 'get_features' && _catalog?.defaultFilter == 'free_trial';
    final trial = arenaMap(row['trial']);
    final canStartTrial = switch (command) {
      'get_trial_options' =>
        _enabled(row['enabled']) && arenaText(row['trial_status']).isEmpty,
      'get_features' when isFreeTrials =>
        _enabled(trial['available']) &&
            arenaText(trial['status']).isEmpty &&
            row['already_owned'] != true,
      _ => false,
    };
    final featureId = int.tryParse(arenaText(row['id']));
    if (canStartTrial && featureId != null && featureId > 0) {
      action('Start trial', () async {
        final days = trial['days'] ?? row['trial_days'] ?? row['days'];
        if (await _confirm(
          'Start trial',
          '$name for ${widget.domain}${days == null ? '' : '\n$days days'}',
        )) {
          await _submit('start_trial', fields: {'feature_id': featureId});
        }
      }, primary: isFreeTrials);
    }

    final canBuy =
        !isFreeTrials &&
        plan?.isRunning != true &&
        row['is_available'] != false &&
        row['already_owned'] != true &&
        arenaText(row['item_code']).isNotEmpty;
    final canPayInInstallments =
        canBuy && row['installment_eligible'] == true && attachedPlan.isEmpty;
    final isFree = row['is_free'] == true;
    if (_catalog?.itemType case final type?) {
      if (canBuy) {
        if (canPayInInstallments) {
          action(
            'Pay Small-Small',
            () => _buyItem(row, type, installment: true),
            outlined: true,
          );
        }
        action(
          isFree ? 'Activate' : 'Buy now',
          () => _buyItem(row, type),
          primary: true,
        );
      }
    }
    if (command == 'get_owned_features' &&
        row['can_toggle'] == true &&
        row['is_enabled'] is bool &&
        arenaText(row['feature_code']).isNotEmpty) {
      final enabled = row['is_enabled'] == true;
      action(enabled ? 'Disable' : 'Enable', () async {
        if (await _confirm(
          enabled ? 'Disable feature' : 'Enable feature',
          name,
        )) {
          await _submit(
            'toggle_feature',
            fields: {
              'feature_code': row['feature_code'],
              'enabled': enabled ? '0' : '1',
            },
          );
        }
      });
    }
    if (command == 'get_deals' &&
        row['already_owned'] != true &&
        row['item_type'] != null &&
        row['item_code'] != null &&
        arenaNumber(row['amount_to_pay']) != null) {
      action('Buy deal', () => _buyOffer(row, bundle: false));
    }
    if (command == 'get_bundles' &&
        row['purchasable'] == true &&
        row['bundle_code'] != null &&
        amount != null) {
      action(
        row['recovery_pending'] == true ? 'Resume purchase' : 'Buy bundle',
        () => _buyOffer(row, bundle: true),
      );
    }
    if (command == 'get_my_bookings' && row['id'] != null) {
      action('View booking', () => _bookingDetail(row['id']));
    }
    if (command == 'get_bundle_requests' && row['id'] != null) {
      action('View request', () => _bundleHistory(row['id']));
    }

    final details = <String>[
      if (status.isNotEmpty) status,
      if (command == 'get_features' && row['is_available'] == false)
        'Coming soon',
      if (command == 'get_owned_features' && row['is_enabled'] is bool)
        row['is_enabled'] == true ? 'Enabled' : 'Disabled',
      if (amount != null) _money(amount),
      for (final field in [
        'purchased_at',
        'current_period_due_date',
        'end_date',
        'expires_at',
        'blocked_reason',
        'scheduled_at',
        'preferred_date',
        'sla_state',
      ])
        if (arenaText(row[field]).isNotEmpty)
          _displayTime(arenaText(row[field])),
      for (final field in ['gifts', 'items'])
        if (arenaRows(row[field]).isNotEmpty)
          'Includes ${arenaRows(row[field]).map(_rowName).where((name) => name.isNotEmpty).join(', ')}',
    ].where((value) => value.isNotEmpty).toList();

    final title = _displayName(name.isEmpty ? _catalog!.label : name);
    if (_purchaseHistory) {
      return _PurchaseCard(
        row,
        _busy || (description.isEmpty && video == null)
            ? null
            : () => _showProductDetails(
                title,
                _displayName(description),
                row,
                video,
              ),
      );
    }
    final hasDetails =
        description.isNotEmpty || video != null || command == 'get_mobile_apps';
    if (hasDetails) {
      actions.insert(
        0,
        TextButton.icon(
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 44),
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          onPressed: _busy
              ? null
              : () => _showProductDetails(title, description, row, video),
          icon: compact ? null : const Icon(Icons.info_outline, size: 18),
          label: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('View details', maxLines: 1),
          ),
        ),
      );
    }

    if (plan != null && plan.isRunning) {
      return _installmentCard(plan, itemActions: actions);
    }
    if (_catalog?.itemType case final type?) {
      return _productCard(
        title: title,
        type: type,
        availability: row['already_owned'] == true
            ? 'Owned'
            : row['is_available'] == false
            ? 'Coming soon'
            : isFreeTrials
            ? _firstText([
                trial['status'],
                if (canStartTrial && featureId != null && featureId > 0)
                  'Free trial available'
                else
                  'Trial unavailable',
              ])
            : isFree
            ? 'Free'
            : 'Available',
        amount: isFreeTrials ? null : amount,
        originalAmount: row['original_price'],
        recommended: row['is_recommended'] == true,
        upgrade: row['is_upgrade'] == true,
        detailsAction: hasDetails ? actions.first : null,
        actions: hasDetails ? actions.sublist(1) : actions,
      );
    }
    return _panel(title, details, actions);
  }

  Future<void> _showProductDetails(
    String title,
    String description,
    ArenaData row,
    Uri? video,
  ) {
    final version = arenaText(row['version_name']);
    final platform = arenaText(row['platform']);
    return showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        constraints: const BoxConstraints(maxWidth: 640),
        insetPadding: const EdgeInsets.all(16),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.only(
                left: 20,
                right: 8,
                top: 6,
                bottom: 6,
              ),
              decoration: BoxDecoration(gradient: AppColors.brandWash),
              child: Row(
                children: [
                  const Expanded(child: Text('Details', style: _headingStyle)),
                  IconButton(
                    tooltip: 'Close details',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(title, style: _headingStyle.copyWith(fontSize: 20)),
                    if (version.isNotEmpty || platform.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          [
                            platform,
                            version,
                          ].where((text) => text.isNotEmpty).join(' · '),
                          style: _detailStyle,
                        ),
                      ),
                    if (description.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: _ArenaDescription(description),
                      ),
                    for (final price in arenaRows(row['price_breakdown']))
                      if (_rowName(price).isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: 8,
                            children: [
                              Text(_rowName(price), style: _detailStyle),
                              Text(
                                _money(price['price'] ?? price['amount']),
                                style: _headingStyle,
                              ),
                            ],
                          ),
                        ),
                    if (video != null) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ArenaVideoScreen(title: title, video: video),
                            ),
                          ),
                          icon: const Icon(Icons.play_circle_outline),
                          label: const Text('Watch video'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _buyItem(
    ArenaData item,
    String type, {
    bool installment = false,
  }) async {
    final fields = <String, dynamic>{
      'item_type': type,
      'item_code': item['item_code'],
    };
    Future<ArenaData> getQuote(String coupon) async => (await _call(
      'get_quote',
      fields: {...fields, 'coupon_code': coupon},
    )).data;

    final ArenaData quote;
    if (installment) {
      quote = await getQuote('');
    } else {
      final review = await showDialog<_PurchaseReviewResult>(
        context: context,
        builder: (_) => _ArenaPurchaseReview(
          item: item,
          domain: widget.domain,
          type: type,
          summary: _walletSummary,
          getQuote: getQuote,
        ),
      );
      if (review == null || !mounted) return;
      if (review.installment) {
        await _startInstallment(item, fields, review.quote);
        return;
      }
      quote = review.quote;
    }
    if (!mounted) return;
    if (installment) {
      await _startInstallment(item, fields, quote);
      return;
    }

    final total = _checkoutTotal(quote, 'total_amount');
    final expected = _purchaseExpectedAmount(item, quote);
    if (expected == null || expected < 0) {
      throw const ArenaException('The quote is missing a price.');
    }
    final coupon = arenaText(arenaMap(quote['coupon'])['code']);
    if (!await _confirm(
      total == 0 ? 'Activate feature' : 'Confirm purchase',
      '${_rowName(item)}\nWallet charge including VAT: ${_money(total)}'
      '${coupon.isEmpty ? '' : '\nCoupon: $coupon'}',
      label: total == 0 ? 'Activate' : 'Pay',
    )) {
      return;
    }
    await _submit(
      'purchase_catalog_item',
      fields: {
        'request_id': arenaRequestId(),
        ...fields,
        'expected_amount': expected,
        'total_amount': total,
        'coupon_code': coupon,
      },
    );
  }

  Future<void> _startInstallment(
    ArenaData item,
    ArenaData fields,
    ArenaData quote,
  ) async {
    final offer = _InstallmentOffer.fromQuote(quote, _walletSummary);
    if (offer == null) {
      _notice('Pay Small-Small is unavailable for this item.');
      return;
    }
    final payment = await showDialog<num>(
      context: context,
      builder: (_) => _ArenaInstallmentReview(
        itemName: _rowName(item),
        domain: widget.domain,
        offer: offer,
        itemType: arenaText(fields['item_type']),
      ),
    );
    if (payment == null || !mounted) return;
    await _submit(
      'start_installment_plan',
      fields: {...fields, 'first_payment_amount': payment},
    );
  }

  Future<void> _buyOffer(ArenaData item, {required bool bundle}) async {
    final total = _checkoutTotal(
      item,
      bundle ? 'payable_total' : 'amount_to_pay',
    );
    final recovery = bundle && item['recovery_pending'] == true;
    if (!await _confirm(
      recovery
          ? 'Resume bundle purchase'
          : bundle
          ? 'Confirm bundle purchase'
          : 'Confirm deal purchase',
      '${_rowName(item)}\nWallet charge: ${_money(total)}',
      label: recovery ? 'Resume' : 'Pay',
    )) {
      return;
    }
    await _submit(
      bundle ? 'purchase_bundle' : 'purchase_deal',
      fields: {
        if (bundle)
          'bundle_code': item['bundle_code']
        else ...{
          'item_type': item['item_type'],
          'item_code': item['item_code'],
        },
        'expected_total': total,
      },
    );
  }
}

Widget _panel(
  String title,
  List<String> details, [
  List<Widget> actions = const [],
]) => _arenaCard(
  Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_displayName(title), style: _headingStyle),
        for (final detail in details)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: _ArenaDescription(_displayName(detail)),
          ),
        if (actions.isNotEmpty) ...[
          _arenaActionGap,
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: actions,
          ),
        ],
      ],
    ),
  ),
);
