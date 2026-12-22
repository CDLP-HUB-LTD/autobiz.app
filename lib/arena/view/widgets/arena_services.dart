part of '../arena_screen.dart';

final _mtnShareBalanceProvider = FutureProvider.autoDispose
    .family<GetCurrentData, String>((ref, domain) async {
      final result = await ref
          .watch(getCurrentUnitRepositoryProvider)
          .getCurrentUnit(
            GetCurrentUnitRequest(
              process: 'au_mobile_website',
              cmd: 'get_current_unit_rate',
              domainName: domain,
            ),
          );
      final data = result.data?.data;
      if (!result.status || data == null || data.currentUnit == null) {
        final message = result.data?.serverMessage ?? result.serverMessage;
        throw ArenaException(
          message?.trim().toLowerCase() == 'invalid domain'
              ? 'The mobile server has no count for this website.'
              : 'Could not load the current transaction count.',
        );
      }
      return data;
    });

class _MtnShareQuote {
  _MtnShareQuote({required this.quantity, required this.data});

  final int quantity;
  final ArenaData data;
  final String requestId = arenaRequestId();

  num? get total => arenaNumber(data['amount_to_pay']);
  num? get expected => arenaNumber(data['expected_total']);
  String get coupon => arenaText(arenaMap(data['coupon'])['code']);
  bool get canProceed =>
      data['can_afford'] != false && data['can_purchase'] != false;
}

extension _ArenaServices on _ArenaSectionState {
  Widget _action(String label, Future<void> Function() action) => TextButton(
    style: autobizCompactActionStyle,
    onPressed: _busy ? null : () => _run(action),
    child: Text(label),
  );

  List<Widget> _serviceContent() => switch (_catalog?.command) {
    'get_owned_features' when _data['status_unavailable'] == true => [
      const ListTile(
        title: Text(
          'Your website could not be reached to check enabled features.',
        ),
      ),
    ],
    'get_hosting' => _hostingContent(),
    'get_deployment_plans' => _deploymentContent(),
    'get_bundle_request_catalog' => [
      _action('Request a custom bundle', _customBundle),
    ],
    'get_overview' => _bookingContent(),
    _ when widget.section == 'mtn_share_count' => _mtnShareContent(),
    _ => const [],
  };

  List<Widget> _mtnShareContent() {
    final balance = ref.watch(_mtnShareBalanceProvider(widget.domain));
    final quote = _mtnQuote;
    return [
      balance.when(
        data: (data) => _panel('Current Transaction Count', [
          '${NumberFormat.decimalPattern().format(data.currentUnit)} units',
          if (data.shareCountRate != null)
            'Standard unit price: ${_money(data.shareCountRate)}',
        ]),
        loading: () => _panel('Current Transaction Count', ['Loading…']),
        error: (error, _) => _panel(
          'Current Transaction Count',
          [
            error is ArenaException
                ? error.message
                : 'Could not load the current transaction count.',
          ],
          [
            TextButton(
              onPressed: () =>
                  ref.invalidate(_mtnShareBalanceProvider(widget.domain)),
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
      _arenaCard(
        Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _mtnShareForm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Purchase Transactions', style: _headingStyle),
                const SizedBox(height: 12),
                TextFormField(
                  enabled: !_busy,
                  initialValue: _mtnQuantity,
                  decoration: const InputDecoration(
                    labelText: 'Quantity',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) => _mtnUnits(value) == null
                      ? 'Enter a positive whole number.'
                      : null,
                  onChanged: (value) => _updateMtnForm(quantity: value),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  enabled: !_busy,
                  initialValue: _mtnCoupon,
                  decoration: const InputDecoration(
                    labelText: 'Coupon code (optional)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => _updateMtnForm(coupon: value),
                ),
                const SizedBox(height: 16),
                const Text('Total including VAT', style: _detailStyle),
                Text(
                  quote == null
                      ? 'Get a quote for the total'
                      : _money(quote.total),
                  style: _headingStyle,
                ),
                if (quote?.coupon.isNotEmpty == true)
                  Text('Coupon applied: ${quote!.coupon}', style: _detailStyle),
                if (quote?.data['can_afford'] == false)
                  const Text(
                    'Your wallet balance is too low.',
                    style: _detailStyle,
                  ),
                if (quote?.data['can_purchase'] == false)
                  Text(
                    _firstText([
                      quote!.data['blocked_reason'],
                      'This purchase is unavailable.',
                    ]),
                    style: _detailStyle,
                  ),
                _arenaActionGap,
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      style: autobizCompactActionStyle,
                      onPressed: _busy
                          ? null
                          : () {
                              if (_mtnShareForm.currentState?.validate() !=
                                  true) {
                                return;
                              }
                              FocusScope.of(context).unfocus();
                              _run(_quoteMtnShares);
                            },
                      child: const Text('Get quote'),
                    ),
                    FilledButton(
                      style: _arenaButtonStyle.merge(autobizCompactActionStyle),
                      onPressed: _busy || quote == null || !quote.canProceed
                          ? null
                          : () => _run(() => _buyMtnShares(quote)),
                      child: const Text('Proceed'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ];
  }

  int? _mtnUnits(String? input) {
    final quantity = int.tryParse(input?.trim() ?? '', radix: 10);
    return quantity != null && quantity > 0 ? quantity : null;
  }

  Future<void> _quoteMtnShares() async {
    final quantity = _mtnUnits(_mtnQuantity);
    if (quantity == null) return;
    final fields = {'quantity': quantity, 'coupon_code': _mtnCoupon.trim()};
    _updateMtnForm();
    final data = (await _call('get_mtn_share_quote', fields: fields)).data;
    if (!mounted) return;

    final quote = _MtnShareQuote(quantity: quantity, data: data);
    if ((quote.total ?? -1) < 0 || (quote.expected ?? -1) < 0) {
      throw const ArenaException('The quote is missing a price.');
    }
    _updateMtnForm(quote: quote);
  }

  Future<void> _buyMtnShares(_MtnShareQuote quote) async {
    if (!await _confirm(
      'Buy MTN Share Count',
      '${quote.quantity} units\nUnit price: ${_money(quote.data['unit_price'])}\n'
          'Wallet charge including VAT: ${_money(quote.total)}'
          '${quote.coupon.isEmpty ? '' : '\nCoupon: ${quote.coupon}'}',
      label: 'Pay',
    )) {
      return;
    }
    await _submit(
      'purchase_mtn_share',
      fields: {
        'quantity': quote.quantity,
        'coupon_code': quote.coupon,
        'amount_to_pay': quote.total,
        'expected_total': quote.expected,
        'request_id': quote.requestId,
      },
      retryable: true,
    );
    if (!mounted) return;
    _updateMtnForm();
    ref.invalidate(_mtnShareBalanceProvider(widget.domain));
  }

  List<Widget> _hostingContent() {
    final current = arenaMap(_data['current']);
    final activePlan = ref.watch(_activeHostingPlanProvider(widget.domain));
    final arenaPlan = arenaText(current['plan_name']);
    final planName = activePlan.valueOrNull ?? arenaPlan;
    bool isCurrent(ArenaData plan) => planName.isEmpty
        ? _enabled(plan['is_current'])
        : arenaText(plan['name']).toLowerCase() == planName.toLowerCase();
    final expires = planName.toLowerCase() == arenaPlan.toLowerCase()
        ? arenaText(current['expires_at'])
        : '';
    final usage = arenaMap(_data['usage']);
    final extension = arenaMap(_data['payment_extension']);
    final agreement = arenaMap(extension['agreement']);
    return [
      if (current.isNotEmpty || planName.isNotEmpty)
        _arenaCard(
          Container(
            decoration: BoxDecoration(gradient: AppColors.brandWash),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                const Text(
                  'Current hosting',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.link,
                  ),
                ),
                Text(
                  activePlan.isLoading ? 'Checking current plan…' : planName,
                  style: _headingStyle.copyWith(fontSize: 20),
                ),
                if (!activePlan.isLoading && expires.isNotEmpty)
                  Text('Expires $expires'),
                if (agreement.isNotEmpty)
                  Text(
                    'Payment extension: ${_money(agreement['total_payable'])} due ${agreement['deadline']}',
                  ),
                if (usage['bandwidth'] != null)
                  _hostingMetric(
                    'Bandwidth',
                    "${usage['bandwidth']} / ${usage['bandwidth_limit'] ?? '—'} units",
                  ),
                if (usage['database_size_mb'] != null)
                  _hostingMetric(
                    'Database',
                    "${usage['database_size_mb']} MB / ${usage['database_limit_gb'] ?? '—'} GB",
                  ),
              ],
            ),
          ),
        ),
      for (final plan in arenaRows(_data['plans']))
        _arenaCard(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Text(
                  _rowName(plan),
                  style: _headingStyle.copyWith(fontSize: 18),
                ),
                for (final price in arenaMap(plan['prices']).entries)
                  _hostingMetric(
                    toBeginningOfSentenceCase(_humanize(price.key)),
                    _money(price.value),
                  ),
                FilledButton(
                  style: _arenaButtonStyle,
                  onPressed: _busy || activePlan.isLoading
                      ? null
                      : () => _run(() => _buyHosting(plan)),
                  child: Text(isCurrent(plan) ? 'Renew' : 'Select plan'),
                ),
                if (!activePlan.isLoading &&
                    isCurrent(plan) &&
                    (plan['payment_extension_offered'] == true ||
                        planName.toLowerCase() != arenaPlan.toLowerCase()) &&
                    extension['enabled'] == true &&
                    agreement.isEmpty)
                  _action(
                    '24-hour extension',
                    () => _buyHosting(plan, extension: true),
                  ),
              ],
            ),
          ),
        ),
      if (usage.isNotEmpty)
        _panel('Capacity add-ons', const [], [
          _action('Extra database', () => _buyCapacity('database')),
          _action('Extra bandwidth', () => _buyCapacity('bandwidth')),
        ]),
    ];
  }

  Future<void> _buyHosting(ArenaData plan, {bool extension = false}) async {
    final raw = plan['billing_cycles'];
    final cycles = raw is List
        ? raw.map(arenaText).where((s) => s.isNotEmpty).toList()
        : <String>[];
    if (cycles.isEmpty) {
      throw const ArenaException('No billing cycles are available.');
    }
    if (!extension) {
      final fields = await showDialog<ArenaData>(
        context: context,
        builder: (_) => _HostingReview(
          plan: plan,
          cycles: cycles,
          getQuote: (cycle, coupon) async => (await _call(
            'get_hosting_quote',
            fields: {
              'plan_name': plan['name'],
              'billing_cycle': cycle,
              'coupon_code': coupon,
            },
          )).data,
        ),
      );
      if (!mounted || fields == null) return;
      await _submit(
        'purchase_hosting',
        fields: {...fields, 'request_id': arenaRequestId()},
        retryable: true,
      );
      if (mounted) ref.invalidate(_activeHostingPlanProvider(widget.domain));
      return;
    }

    final choice = await _choose(
      'Billing cycle',
      cycles.map(_humanize).toList(),
      outlined: true,
    );
    if (!mounted || choice == null) return;
    final fields = <String, dynamic>{
      'plan_name': plan['name'],
      'billing_cycle': cycles[choice],
    };
    final quote = (await _call(
      'get_hosting_extension_quote',
      fields: fields,
    )).data;
    final terms = arenaText(quote['terms']);
    if (terms.isEmpty || arenaNumber(quote['total_payable']) == null) {
      throw const ArenaException('The hosting extension quote is incomplete.');
    }
    if (await _confirm(
      'Confirm hosting extension',
      '$terms\n\nTotal payable: ${_money(quote['total_payable'])}',
      label: 'Agree',
    )) {
      await _submit('agree_hosting_extension', fields: fields);
    }
  }

  Future<void> _buyCapacity(String resource) async {
    final unit = resource == 'database' ? 'GB' : 'units';
    final values = await _form('Extra $resource', [
      _Field('Quantity ($unit)', required: true, numeric: true),
    ], label: 'Get quote');
    if (values == null) return;
    final quantity = int.tryParse(values.single);
    if (quantity == null || quantity <= 0) {
      throw const ArenaException('Enter a positive whole number.');
    }
    final fields = <String, dynamic>{
      'resource_type': resource,
      'quantity': quantity,
    };
    final quote = (await _call(
      'get_capacity_addon_quote',
      fields: fields,
    )).data;
    final total = _checkoutTotal(quote, 'expected_total');
    if (!await _confirm(
      'Confirm capacity purchase',
      'Extra $resource: $quantity $unit\nWallet charge including VAT: ${_money(total)}',
      label: 'Pay',
    )) {
      return;
    }
    await _submit(
      'purchase_capacity_addon',
      fields: {
        ...fields,
        'expected_total': total,
        'request_id': arenaRequestId(),
      },
      retryable: true,
    );
  }

  List<Widget> _deploymentContent() => [
    if (arenaText(_data['page_intro']).isNotEmpty)
      ListTile(subtitle: Text(arenaText(_data['page_intro']))),
    for (final plan in arenaRows(_data['plans']))
      _panel(
        _rowName(plan),
        [
          arenaText(plan['summary']),
          '${_money(plan['price'])} per month',
          if (arenaText(plan['expires_at']).isNotEmpty)
            'Expires: ${plan['expires_at']}',
        ],
        [
          if (arenaNumber(plan['price']) != null && plan['code'] != null)
            _action('Subscribe', () => _subscribeDeployment(plan)),
        ],
      ),
    for (final row in arenaRows(_data['history']))
      ListTile(
        title: Text(_rowName(row)),
        subtitle: Text(arenaText(row['status'])),
      ),
  ];

  Future<void> _subscribeDeployment(ArenaData plan) async {
    final max = arenaNumber(_data['max_months'])?.toInt() ?? 12;
    final values = await _form('Deployment & Maintenance', [
      _Field('Months (1–$max)', required: true, numeric: true, initial: '1'),
    ], label: 'Review payment');
    if (values == null) return;
    final months = int.tryParse(values.single);
    if (months == null || months < 1 || months > max) {
      throw ArenaException('Choose between 1 and $max months.');
    }
    final total = arenaNumber(plan['price'])! * months;
    if (!await _confirm(
      'Confirm subscription',
      '${_rowName(plan)} · $months months\nWallet charge: ${_money(total)}',
      label: 'Pay',
    )) {
      return;
    }
    await _submit(
      'subscribe_deployment',
      fields: {
        'plan_code': plan['code'],
        'months': months,
        'expected_total': total,
        'request_id': arenaRequestId(),
      },
      retryable: true,
    );
  }

  Future<void> _customBundle() async {
    final available = [
      for (final key in ['features', 'vendors', 'mobile_apps'])
        ...arenaRows(
          _data[key],
        ).where((item) => item['type'] != null && item['code'] != null),
    ];
    if (available.isEmpty) {
      throw const ArenaException('No items are available to bundle.');
    }
    final items = await showDialog<List<ArenaData>>(
      context: context,
      builder: (context) {
        final selected = <int>{};
        return StatefulBuilder(
          builder: (context, update) => AlertDialog(
            title: const Text('Choose bundle items'),
            content: SizedBox(
              width: 420,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: available.length,
                itemBuilder: (context, index) => CheckboxListTile(
                  title: Text(_rowName(available[index])),
                  subtitle: Text(_money(available[index]['price'])),
                  value: selected.contains(index),
                  onChanged: (value) => update(() {
                    if (value == true) {
                      selected.add(index);
                    } else {
                      selected.remove(index);
                    }
                  }),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: _arenaButtonStyle,
                onPressed: selected.isEmpty
                    ? null
                    : () => Navigator.pop(context, [
                        for (final index in selected) available[index],
                      ]),
                child: const Text('Continue'),
              ),
            ],
          ),
        );
      },
    );
    if (items == null) return;
    final values = await _form('Custom bundle', [
      const _Field('Bundle name', required: true),
      const _Field('Proposed price (₦)', required: true, numeric: true),
    ], label: 'Submit request');
    if (values == null) return;
    await _submit(
      'submit_bundle_request',
      fields: {
        'items': [
          for (final item in items)
            {'type': item['type'], 'code': item['code']},
        ],
        'bundle_name': values[0],
        'proposed_price': arenaNumber(values[1]),
        'submission_key': arenaRequestId(),
      },
      retryable: true,
    );
  }

  Future<void> _bundleHistory(Object id) async {
    final request = <String, dynamic>{'request_id': id};
    final firstPage = (await _call(
      'get_negotiation_history',
      fields: request,
    )).data;
    final record = arenaMap(firstPage['request']);
    final history = [...arenaRows(firstPage['data'])];
    final cursors = <Object>{};
    Object? cursor = firstPage['next_cursor'];
    while (mounted && cursor != null && cursor != '' && cursors.add(cursor)) {
      final page = (await _call(
        'get_negotiation_history',
        fields: {...request, 'cursor': cursor},
      )).data;
      history.addAll(arenaRows(page['data']));
      cursor = page['next_cursor'];
    }
    final details = [
      'Status: ${arenaText(record['status'])}',
      'Proposed: ${_money(record['proposed_price'])}',
      if (record['counter_price'] != null)
        'Counteroffer: ${_money(record['counter_price'])}',
      for (final item in history)
        [
          item['actor_name'],
          item['event_type'],
          item['notes'],
          item['created_at'],
        ].map(arenaText).where((text) => text.isNotEmpty).join(' · '),
    ];
    final countered = record['status'] == 'countered';
    final choice = await _choose(
      _rowName(record),
      countered
          ? ['Accept counteroffer', 'Decline counteroffer', 'Make counteroffer']
          : const [],
      details: details.join('\n\n'),
    );
    if (choice == null) return;
    if (choice == 2) {
      final values = await _form('Counteroffer', [
        const _Field('Proposed price (₦)', required: true, numeric: true),
        const _Field('Notes'),
      ], label: 'Send offer');
      if (values != null) {
        await _submit(
          'counter_offer',
          fields: {
            ...request,
            'proposed_price': arenaNumber(values[0]),
            'notes': values[1],
          },
        );
      }
    } else if (await _confirm(
      choice == 0 ? 'Accept counteroffer' : 'Decline counteroffer',
      '${_rowName(record)} · ${_money(record['counter_price'])}',
    )) {
      await _submit(
        choice == 0 ? 'accept_counter' : 'decline_counter',
        fields: request,
      );
    }
  }

  List<Widget> _bookingContent() {
    final subscription = arenaMap(_data['subscription']);
    final types = arenaRows(_data['session_types']);
    if (_tab == 1) {
      return [
        if (types.isNotEmpty)
          _panel('Use plan', const [], [
            for (final type in types)
              if (type['id'] != null)
                _action(_rowName(type), () => _book(type)),
          ]),
      ];
    }
    return [
      if (subscription.isNotEmpty)
        _panel(
          'Support plan',
          [
            _rowName(subscription),
            arenaText(subscription['status']),
            for (final field in ['expires_at', 'next_renewal_at'])
              if (subscription[field] != null) arenaText(subscription[field]),
          ],
          [
            if (subscription['auto_renew'] != null)
              _action(
                _enabled(subscription['auto_renew'])
                    ? 'Turn off auto-renew'
                    : 'Turn on auto-renew',
                () => _setRenewal(!_enabled(subscription['auto_renew'])),
              ),
          ],
        ),
      for (final type in types)
        _panel(
          _rowName(type),
          [
            if (type['description'] != null) arenaText(type['description']),
            if (_confirmedTotal(type['total_amount']) != null)
              _money(_confirmedTotal(type['total_amount'])),
          ],
          [
            if (type['id'] != null &&
                _confirmedTotal(type['total_amount']) != null)
              _action('Subscribe', () => _subscribeSession(type)),
          ],
        ),
      for (final invoice in arenaRows(_data['unpaid_invoices']))
        _panel(
          'Unpaid invoice #${invoice['id']}',
          [_money(invoice['total_amount']), arenaText(invoice['created_at'])],
          [
            if (invoice['id'] != null &&
                _confirmedTotal(invoice['total_amount']) != null)
              _action('Pay invoice', () async {
                if (!await _confirm(
                  'Confirm invoice payment',
                  'Invoice #${invoice['id']}\nWallet charge: ${_money(invoice['total_amount'])}',
                  label: 'Pay',
                )) {
                  return;
                }
                await _submit(
                  'pay_invoice',
                  fields: {
                    'invoice_id': invoice['id'],
                    'expected_total': _confirmedTotal(invoice['total_amount']),
                    'idempotency_token': arenaRequestId(),
                  },
                  retryable: true,
                );
              }),
          ],
        ),
    ];
  }

  Future<void> _setRenewal(bool enable) async {
    if (await _confirm(
      'Support plan auto-renewal',
      enable
          ? 'Renew the support plan automatically from your AutoBiz wallet.'
          : 'Stop automatic renewal for this support plan.',
    )) {
      await _submit(
        'set_auto_renew',
        fields: {'auto_renew': enable ? '1' : '0'},
      );
    }
  }

  Future<void> _subscribeSession(ArenaData type) async {
    final values = await _form('Support plan', [
      const _Field('Coupon code (optional)'),
    ], label: 'Review payment');
    if (values == null) return;
    final coupon = values.single;
    final total = coupon.isEmpty
        ? _confirmedTotal(type['total_amount'])
        : _confirmedTotal(
            (await _call(
              'apply_coupon',
              fields: {'code': coupon, 'session_type_id': type['id']},
            )).data['total_amount'],
          );
    if (total == null) {
      throw const ArenaException('The support plan price is unavailable.');
    }
    if (!await _confirm(
      'Confirm support plan',
      '${_rowName(type)}\nWallet charge including VAT: ${_money(total)}',
      label: 'Subscribe',
    )) {
      return;
    }
    await _submit(
      'subscribe_plan',
      fields: {
        'session_type_id': type['id'],
        'coupon_code': coupon,
        'expected_total': total,
        'idempotency_token': arenaRequestId(),
      },
      retryable: true,
    );
  }

  Future<void> _book(ArenaData type) async {
    final values = await _form('Book a session', [
      const _Field('Subject', required: true),
      const _Field('Description', required: true),
      const _Field('Preferred date (YYYY-MM-DD, optional)'),
      const _Field('Preferred time (HH:MM, optional)'),
      const _Field('Additional notes (optional)'),
    ]);
    if (values == null) return;
    if (values[2].isNotEmpty &&
        DateFormat('yyyy-MM-dd').tryParseStrict(values[2]) == null) {
      throw const ArenaException('Enter a valid date in YYYY-MM-DD format.');
    }
    if (values[3].isNotEmpty &&
        !RegExp(r'^([01][0-9]|2[0-3]):[0-5][0-9]$').hasMatch(values[3])) {
      throw const ArenaException('Enter a valid time in HH:MM format.');
    }
    final files = await _selectAttachments('Review booking', values[0]);
    if (files == null) return;
    await _submit(
      'create_booking',
      fields: {
        'session_type_id': type['id'],
        'subject': values[0],
        'description': values[1],
        'preferred_date': values[2],
        'preferred_time': values[3],
        'additional_notes': values[4],
        'idempotency_token': arenaRequestId(),
      },
      attachments: files,
      retryable: true,
    );
  }

  Future<void> _bookingDetail(Object id) async {
    final fields = <String, dynamic>{'booking_id': id};
    final data = (await _call('get_booking_detail', fields: fields)).data;
    final booking = arenaMap(data['booking']);
    final meeting = Uri.tryParse(arenaText(booking['meeting_link']));
    final hasMeeting =
        meeting != null && meeting.scheme == 'https' && meeting.hasAuthority;
    final detail = [
      for (final name in [
        'description',
        'status',
        'scheduled_at',
        'preferred_date',
        'preferred_time',
        'additional_notes',
      ])
        if (arenaText(booking[name]).isNotEmpty) arenaText(booking[name]),
      for (final entry in arenaRows(data['history']))
        [
          entry['status'] ?? entry['new_status'],
          entry['created_at'],
        ].map(arenaText).join(' · '),
      for (final comment in arenaRows(data['comments']))
        [
          comment['staff_author_name'] ?? comment['author_name'],
          comment['comment'],
          comment['created_at'],
        ].map(arenaText).where((text) => text.isNotEmpty).join(' · '),
    ];
    final attachments = arenaRows(data['attachments']);
    final links = <(String, Uri)>[
      if (hasMeeting) ('Open meeting', meeting),
      for (final attachment in attachments)
        if (Uri.tryParse(arenaText(attachment['url'] ?? attachment['file_url']))
            case final url?)
          if (url.scheme == 'https' && url.hasAuthority)
            (
              _firstText([
                attachment['filename'],
                attachment['name'],
                'Open attachment',
              ]),
              url,
            ),
    ];
    final choice = await _choose(_rowName(booking), [
      'Add comment',
      for (final link in links) link.$1,
    ], details: detail.join('\n\n'));
    if (choice == null) return;
    if (choice > 0) {
      if (!await launchUrl(
        links[choice - 1].$2,
        mode: LaunchMode.externalApplication,
      )) {
        _notice('Could not open the link.');
      }
      return;
    }
    final values = await _form('Add comment', [
      const _Field('Comment', required: true),
    ]);
    if (values == null) return;
    final files = await _selectAttachments('Review comment', values.single);
    if (files == null) return;
    await _submit(
      'add_comment',
      fields: {...fields, 'comment': values.single},
      attachments: files,
    );
  }

  Future<List<XFile>?> _selectAttachments(String title, String content) async {
    final choice = await _choose(title, [
      'Submit',
      'Attach images',
    ], details: content);
    if (choice == null) return null;
    if (choice == 0) return const [];
    final files = await ImagePicker().pickMultiImage(limit: 5);
    if (files.isEmpty) return null;
    if (files.length > 5) {
      throw const ArenaException('Choose up to five images.');
    }
    for (final file in files) {
      final extension = file.name.split('.').last.toLowerCase();
      if (!['jpg', 'jpeg', 'png', 'gif'].contains(extension) ||
          await file.length() > 5 * 1024 * 1024) {
        throw const ArenaException(
          'Choose JPG, PNG or GIF images up to 5 MB each.',
        );
      }
    }
    return await _confirm(
          title,
          '$content\n\n${files.map((file) => file.name).join('\n')}',
          label: 'Submit',
        )
        ? files
        : null;
  }

  Future<int?> _choose(
    String title,
    List<String> choices, {
    String details = '',
    bool outlined = false,
  }) {
    if (!mounted) return Future.value();
    return showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title.isEmpty ? widget.title : title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (details.isNotEmpty) Text(details),
              for (var i = 0; i < choices.length; i++)
                if (outlined)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.primarySoft,
                        minimumSize: const Size(0, 52),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context, i),
                      child: Row(
                        children: [
                          Expanded(child: Text(choices[i])),
                          const SizedBox(width: 8),
                          const Icon(Icons.chevron_right, size: 20),
                        ],
                      ),
                    ),
                  )
                else
                  TextButton(
                    onPressed: () => Navigator.pop(context, i),
                    child: Text(choices[i]),
                  ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

String _humanize(String value) => value.replaceAll('_', ' ');
bool _enabled(Object? value) => value == true || value == 1 || value == '1';
num? _confirmedTotal(Object? value) {
  final amount = arenaNumber(value);
  return amount != null && amount >= 0 ? amount : null;
}

num _checkoutTotal(ArenaData quote, String key) {
  if (quote['can_purchase'] == false) {
    throw ArenaException(
      arenaText(quote['blocked_reason']).isEmpty
          ? 'This purchase is unavailable.'
          : arenaText(quote['blocked_reason']),
    );
  }
  if (quote['can_afford'] == false) {
    throw const ArenaException('Your wallet balance is too low.');
  }
  final total = arenaNumber(quote[key]);
  if (total == null || total < 0) {
    throw const ArenaException('The quote is missing a price.');
  }
  return total;
}

Widget _hostingMetric(String label, String value) => Wrap(
  alignment: WrapAlignment.spaceBetween,
  spacing: 8,
  runSpacing: 2,
  children: [
    Text(label, style: _detailStyle.copyWith(fontSize: 13)),
    Text(
      value,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    ),
  ],
);
