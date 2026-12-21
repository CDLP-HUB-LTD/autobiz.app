part of '../arena_screen.dart';

final _activeHostingPlanProvider = FutureProvider.autoDispose
    .family<String?, String>((ref, domain) async {
      final response = await ref
          .watch(getHostingRepositoryProvider)
          .getHosting(
            GetHostingRequest(
              process: 'au_mobile_website',
              cmd: 'get_available_hosting',
              domainName: domain,
            ),
          );
      final hosting = response.data?.data;
      if (!response.status || hosting == null) return null;
      final current = _firstText([
        hosting.hosting,
        for (final plan in hosting.hostingPlans ?? const [])
          if (plan.isCurrentPlan?.toLowerCase() == 'yes') plan.name,
      ]);
      return current.isEmpty ? null : current;
    });

class _HostingReview extends StatefulWidget {
  const _HostingReview({
    required this.plan,
    required this.cycles,
    required this.getQuote,
  });

  final ArenaData plan;
  final List<String> cycles;
  final Future<ArenaData> Function(String cycle, String coupon) getQuote;

  @override
  State<_HostingReview> createState() => _HostingReviewState();
}

class _HostingReviewState extends State<_HostingReview> {
  final _coupon = TextEditingController();
  late String _cycle = widget.cycles.contains('monthly')
      ? 'monthly'
      : widget.cycles.first;
  String _quotedCoupon = '';
  late Future<ArenaData> _quote = widget.getQuote(_cycle, '');

  @override
  void dispose() {
    _coupon.dispose();
    super.dispose();
  }

  void _loadQuote(String cycle, String code) {
    setState(() {
      _cycle = cycle;
      _quotedCoupon = code;
      _quote = widget.getQuote(cycle, code);
    });
  }

  @override
  Widget build(BuildContext context) {
    final prices = arenaMap(widget.plan['prices']);
    return FutureBuilder<ArenaData>(
      future: _quote,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState != ConnectionState.done;
        final quote = loading ? null : snapshot.data;
        final total = arenaNumber(quote?['expected_total']);
        final edited = _coupon.text.trim() != _quotedCoupon;
        final canPay =
            total != null &&
            total >= 0 &&
            quote?['can_afford'] != false &&
            quote?['can_purchase'] != false &&
            !edited;

        return AlertDialog(
          title: Text('Payment details for ${_rowName(widget.plan)}'),
          scrollable: true,
          content: SizedBox(
            width: 460,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Billing cycle', style: _headingStyle),
                const SizedBox(height: 10),
                for (final cycle in widget.cycles)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _cycleOption(cycle, prices),
                  ),
                const SizedBox(height: 8),
                const Text('Payment summary', style: _headingStyle),
                const SizedBox(height: 8),
                if (loading)
                  const LinearProgressIndicator()
                else if (snapshot.hasError) ...[
                  Text(
                    snapshot.error is ArenaException
                        ? snapshot.error.toString()
                        : 'Could not load the hosting quote.',
                    style: const TextStyle(color: AppColors.error),
                  ),
                  TextButton(
                    onPressed: () => _loadQuote(_cycle, _coupon.text.trim()),
                    child: const Text('Retry quote'),
                  ),
                ] else if (quote != null)
                  _summary(quote),
                if (arenaMap(quote?['extension_agreement']).isEmpty) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: _coupon,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: loading
                        ? null
                        : (value) => _loadQuote(_cycle, value.trim()),
                    decoration: InputDecoration(
                      labelText: 'Coupon code (optional)',
                      suffixIcon: TextButton(
                        onPressed: loading
                            ? null
                            : () => _loadQuote(_cycle, _coupon.text.trim()),
                        child: const Text('Apply'),
                      ),
                    ),
                  ),
                  if (!loading && edited)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        'Apply the coupon change before paying.',
                        style: _detailStyle,
                      ),
                    ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            FilledButton(
              style: _arenaButtonStyle,
              onPressed: !canPay
                  ? null
                  : () => Navigator.pop(context, <String, dynamic>{
                      'plan_name': widget.plan['name'],
                      'billing_cycle': _cycle,
                      'expected_total': total,
                      'coupon_code': arenaText(
                        arenaMap(quote?['coupon'])['code'],
                      ),
                    }),
              child: const Text('Pay with wallet'),
            ),
          ],
        );
      },
    );
  }

  Widget _cycleOption(String cycle, ArenaData prices) {
    final selected = cycle == _cycle;
    final label = switch (cycle) {
      'monthly' => 'Monthly',
      'quarterly' => 'Quarterly',
      'semi_annual' => 'Half year',
      'annual' => 'Yearly',
      _ => _humanize(cycle),
    };
    final months = switch (cycle) {
      'quarterly' => 3,
      'semi_annual' => 6,
      'annual' => 12,
      _ => 1,
    };
    final price = arenaNumber(prices[cycle]);
    final monthly = arenaNumber(prices['monthly']);
    final saving = monthly == null || price == null
        ? 0
        : monthly * months - price;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? AppColors.primarySoft : null,
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.border,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        ),
        onPressed: selected ? () {} : () => _loadQuote(cycle, _quotedCoupon),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label),
                  if (price != null)
                    Text(
                      saving > 0
                          ? '${_money(price)} · Save ${_money(saving)}'
                          : _money(price),
                      style: _detailStyle,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summary(ArenaData quote) {
    final coupon = arenaMap(quote['coupon']);
    final discount = arenaNumber(coupon['discount']) ?? 0;
    final base = arenaNumber(quote['base_amount']);
    final fee = arenaNumber(quote['extension_fee']) ?? 0;
    final vatRate = quote['vat_status'] == 'off'
        ? 0
        : arenaNumber(quote['vat_percentage']);
    final beforeCoupon = base == null || vatRate == null
        ? null
        : base + fee + ((base + fee) * vatRate).round() / 100;
    final total = arenaNumber(quote['expected_total']);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (base != null) Text('Base amount: ${_money(base)}'),
        if (discount > 0) Text('Coupon discount: −${_money(discount)}'),
        if (fee > 0) Text('Payment extension: ${_money(fee)}'),
        if (arenaNumber(quote['vat_amount']) case final vat?)
          Text('VAT: ${_money(vat)}'),
        if (discount > 0 && beforeCoupon != null)
          Text('Total before coupon: ${_money(beforeCoupon)}'),
        const SizedBox(height: 6),
        Text(
          total == null
              ? 'The quote is missing a total.'
              : 'Grand total: ${_money(total)}',
          style: _headingStyle,
        ),
        if (quote['can_purchase'] == false)
          Text(
            _firstText([
              quote['blocked_reason'],
              'This purchase is unavailable.',
            ]),
            style: const TextStyle(color: AppColors.error),
          )
        else if (quote['can_afford'] == false)
          Text(
            'Insufficient wallet balance'
            '${arenaNumber(quote['wallet_balance']) == null ? '.' : ' (${_money(quote['wallet_balance'])}).'}',
            style: const TextStyle(color: AppColors.error),
          ),
      ],
    );
  }
}
