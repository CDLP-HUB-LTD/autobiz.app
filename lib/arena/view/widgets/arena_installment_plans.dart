part of '../arena_screen.dart';

final _installmentMoneyPattern = RegExp(r'^(?:\d+(?:\.\d{0,2})?|\.\d{1,2})$');

num? _installmentAmount(String input) {
  final value = input.trim();
  return _installmentMoneyPattern.hasMatch(value) ? arenaNumber(value) : null;
}

final _ownedAppPlansProvider = FutureProvider.autoDispose
    .family<List<ArenaData>, String>((ref, domain) async {
      final repository = ref.watch(arenaRepositoryProvider);
      final plans = <ArenaData>[];
      for (var page = 1; ; page++) {
        final reply = await repository.call(
          ArenaRequest(
            'get_installment_plans',
            domain: domain,
            fields: {'status': '', 'page': page},
          ),
        );
        plans.addAll(
          arenaRows(reply.data['items']).where(
            (row) =>
                row['item_type'] == 'mobile_app' &&
                _InstallmentPlan(row, itemName: '').isRunning,
          ),
        );
        final pagination = arenaMap(reply.data['pagination']);
        if (pagination['has_more'] != true &&
            (arenaNumber(pagination['total_pages']) ?? page) <= page) {
          return plans;
        }
      }
    });

ArenaData _planSnapshot(Object? value) {
  if (value is! String || value.isEmpty) return arenaMap(value);
  try {
    return arenaMap(jsonDecode(value));
  } on FormatException {
    return const {};
  }
}

List<ArenaData> _withOwnedAppPlans(
  List<ArenaData> rows,
  List<ArenaData> plans,
) {
  final byVersion = <String, ArenaData>{};
  for (final plan in plans) {
    final catalog = _planSnapshot(plan['catalog_snapshot']);
    final apps = _planSnapshot(plan['mobile_app_snapshot']);
    for (final value in [
      plan['item_code'],
      catalog['android_app_key'],
      catalog['ios_app_key'],
      arenaMap(apps['android'])['version_code'],
      arenaMap(apps['ios'])['version_code'],
    ]) {
      final version = arenaText(value);
      if (version.isNotEmpty) byVersion.putIfAbsent(version, () => plan);
    }
  }

  final seen = <Object>{};
  final merged = <ArenaData>[];
  for (final row in rows) {
    final plan = byVersion[arenaText(row['version_code'])];
    if (plan == null) {
      merged.add(row);
    } else if (plan['id'] == null || seen.add(plan['id'])) {
      merged.add({
        ...row,
        'name': _firstText([plan['item_name'], row['name']]),
        'installment_plan': plan,
      });
    }
  }
  return merged;
}

class _InstallmentPlan {
  const _InstallmentPlan(this.data, {required this.itemName});

  final ArenaData data;
  final String itemName;

  Object? get id => data['id'];
  String get name =>
      _firstText([itemName, data['item_name'], 'Pay Small-Small']);
  String get status => arenaText(data['status']).toLowerCase();
  bool get suspended => status == 'suspended';
  bool get isRunning =>
      const {'active', 'pending', 'suspended'}.contains(status);
  num? get paid => arenaNumber(data['amount_paid']);
  num? get total => arenaNumber(data['total_amount']);
  bool get requiresFullPayment => _enabled(data['requires_full_payment']);
  String get nextDate =>
      _firstText([data['next_due_date'], data['current_period_due_date']]);

  num? get remaining {
    final principal = total;
    final paidSoFar = paid;
    if (principal == null ||
        paidSoFar == null ||
        principal < 0 ||
        paidSoFar < 0) {
      return null;
    }
    return ((principal * 100).round() - (paidSoFar * 100).round()).clamp(
          0,
          double.infinity,
        ) /
        100;
  }

  num? get minimum {
    final left = remaining;
    if (left == null || left <= 0) return null;
    if (requiresFullPayment) return left;
    final amount = arenaNumber(
      data[suspended ? 'restore_amount' : 'minimum_period_amount'],
    );
    if (suspended && (amount == null || amount <= 0)) return left;
    return amount == null || amount <= 0 ? null : amount.clamp(0, left);
  }

  bool get canPay =>
      (arenaNumber(id) ?? 0) > 0 &&
      (status == 'active' || suspended) &&
      minimum != null;

  String get paymentLabel =>
      suspended ? 'Pay to Restore Access' : 'Pay Installment';
}

extension _ArenaInstallmentPlans on _ArenaSectionState {
  Widget _installmentCard(
    _InstallmentPlan plan, {
    List<Widget> itemActions = const [],
  }) {
    final total = plan.total;
    final paid = plan.paid;
    final remaining = plan.remaining;
    final minimum = plan.minimum;
    final dueDate = DateTime.tryParse(plan.nextDate);
    return _arenaCard(
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(plan.name, style: _headingStyle)),
                if (plan.status.isNotEmpty)
                  _ProductBadge(
                    '${plan.status[0].toUpperCase()}${plan.status.substring(1)}',
                  ),
              ],
            ),
            if (total != null && total > 0 && paid != null) ...[
              const SizedBox(height: 10),
              LinearProgressIndicator(value: (paid / total).clamp(0.0, 1.0)),
              const SizedBox(height: 6),
              Text(
                '${_money(paid)} of ${_money(total)} paid',
                style: _detailStyle,
              ),
            ],
            if (remaining != null)
              Text(
                'Remaining before VAT: ${_money(remaining)}',
                style: _detailStyle,
              ),
            if (plan.isRunning && plan.nextDate.isNotEmpty)
              Text(
                'Next repayment: ${dueDate == null ? plan.nextDate : DateFormat.yMMMd().format(dueDate)}',
                style: _detailStyle,
              ),
            if (plan.suspended && minimum != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  (plan.requiresFullPayment || minimum == remaining)
                      ? 'Pay the full remaining balance (${_money(minimum)}) to restore access.'
                      : 'Pay the missed installments (${_money(minimum)}) to restore access.',
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            if (plan.canPay || itemActions.isNotEmpty) ...[
              _arenaActionGap,
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (plan.canPay)
                    OutlinedButton(
                      onPressed: _busy
                          ? null
                          : () => _run(() => _payInstallment(plan)),
                      child: Text(plan.paymentLabel),
                    ),
                  ...itemActions,
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _payInstallment(_InstallmentPlan plan) async {
    final minimum = plan.minimum;
    final remaining = plan.remaining;
    if (!plan.canPay || minimum == null || remaining == null) return;
    final summary = _walletSummary;
    final rate = switch (summary['vat_status']) {
      'off' => 0,
      'on' => arenaNumber(summary['vat_percentage']),
      _ => null,
    };
    final amount = await showDialog<num>(
      context: context,
      builder: (_) => _InstallmentPaymentReview(
        plan: plan,
        minimum: minimum,
        remaining: remaining,
        vatPercentage: rate,
        wallet: arenaNumber(summary['wallet_balance']),
      ),
    );
    if (!mounted || amount == null) return;
    await _submit(
      'pay_installment',
      fields: {
        'plan_id': plan.id,
        'amount': amount,
        'request_id': arenaRequestId(),
      },
      retryable: true,
    );
    if (mounted) ref.invalidate(_ownedAppPlansProvider(widget.domain));
  }
}

class _InstallmentPaymentReview extends StatefulWidget {
  const _InstallmentPaymentReview({
    required this.plan,
    required this.minimum,
    required this.remaining,
    required this.vatPercentage,
    required this.wallet,
  });

  final _InstallmentPlan plan;
  final num minimum;
  final num remaining;
  final num? vatPercentage;
  final num? wallet;

  @override
  State<_InstallmentPaymentReview> createState() =>
      _InstallmentPaymentReviewState();
}

class _InstallmentPaymentReviewState extends State<_InstallmentPaymentReview> {
  late final _amount = TextEditingController(
    text: widget.minimum.toStringAsFixed(2),
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = _installmentAmount(_amount.text);
    final valid =
        amount != null &&
        amount >= widget.minimum &&
        amount <= widget.remaining;
    final percentage = widget.vatPercentage;
    final vat = valid && percentage != null
        ? (amount * percentage).round() / 100
        : null;
    final charge = valid && vat != null
        ? ((amount * 100).round() + (vat * 100).round()) / 100
        : null;
    final wallet = widget.wallet;
    final insufficient = valid && wallet != null && (charge ?? amount) > wallet;

    return AlertDialog(
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      buttonPadding: const EdgeInsets.symmetric(horizontal: 4),
      actionsOverflowButtonSpacing: 8,
      scrollable: true,
      title: Text(widget.plan.paymentLabel),
      content: SizedBox(
        width: 440,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.plan.name, style: _headingStyle),
            const SizedBox(height: 8),
            Text('Remaining before VAT: ${_money(widget.remaining)}'),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              readOnly: widget.minimum == widget.remaining,
              onChanged: (_) => setState(() {}),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Payment before VAT',
                prefixText: '₦ ',
                helperText: 'Minimum: ${_money(widget.minimum)}',
                errorText: valid || _amount.text.isEmpty
                    ? null
                    : 'Enter ${_money(widget.minimum)} to ${_money(widget.remaining)}.',
                errorMaxLines: 3,
              ),
            ),
            if (widget.minimum < widget.remaining)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => setState(
                    () => _amount.text = widget.remaining.toStringAsFixed(2),
                  ),
                  child: const Text('Pay remaining balance'),
                ),
              ),
            if (valid) ...[
              const SizedBox(height: 8),
              if (charge != null) ...[
                Text('VAT: ${_money(vat)}', style: _detailStyle),
                Text(
                  'Total including VAT: ${_money(charge)}',
                  style: _headingStyle,
                ),
              ] else
                const Text(
                  'Applicable VAT is calculated by the server.',
                  style: _detailStyle,
                ),
            ],
            if (insufficient)
              const Text(
                'Your wallet balance is too low.',
                style: TextStyle(color: AppColors.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: _arenaButtonStyle,
          onPressed: valid && !insufficient
              ? () => Navigator.pop(context, amount)
              : null,
          child: const Text('Confirm Payment'),
        ),
      ],
    );
  }
}
