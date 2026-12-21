part of '../arena_screen.dart';

typedef _PurchaseReviewResult = ({ArenaData quote, bool installment});

num? _purchaseExpectedAmount(ArenaData item, ArenaData quote) =>
    arenaNumber(quote['expected_amount']) ??
    ((quote['is_free'] == true || item['is_free'] == true) &&
            arenaNumber(quote['total_amount']) == 0
        ? 0
        : null);

class _ArenaPurchaseReview extends StatefulWidget {
  const _ArenaPurchaseReview({
    required this.item,
    required this.domain,
    required this.type,
    required this.summary,
    required this.getQuote,
  });

  final ArenaData item;
  final String domain;
  final String type;
  final ArenaData summary;
  final Future<ArenaData> Function(String coupon) getQuote;

  @override
  State<_ArenaPurchaseReview> createState() => _ArenaPurchaseReviewState();
}

class _ArenaPurchaseReviewState extends State<_ArenaPurchaseReview> {
  final _coupon = TextEditingController();
  late Future<ArenaData> _quote;
  String _quotedCoupon = '';

  @override
  void initState() {
    super.initState();
    _quote = widget.getQuote('');
  }

  @override
  void dispose() {
    _coupon.dispose();
    super.dispose();
  }

  void _applyCoupon() {
    FocusScope.of(context).unfocus();
    setState(() {
      _quotedCoupon = _coupon.text.trim();
      _quote = widget.getQuote(_quotedCoupon);
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final description = _firstText([item['description'], item['version_info']]);
    final label = switch (widget.type) {
      'feature' => 'Activate feature',
      'mobile_app' => 'Buy app',
      _ => 'Buy vendor',
    };

    return FutureBuilder<ArenaData>(
      future: _quote,
      builder: (context, snapshot) {
        final quote = snapshot.data;
        final total = arenaNumber(quote?['total_amount']);
        final expected = quote == null
            ? null
            : _purchaseExpectedAmount(item, quote);
        final loading = snapshot.connectionState == ConnectionState.waiting;
        final applied = _coupon.text.trim() == _quotedCoupon;
        final ready =
            !loading &&
            !snapshot.hasError &&
            applied &&
            total != null &&
            total >= 0 &&
            expected != null &&
            expected >= 0;
        final canBuy =
            ready &&
            quote?['can_afford'] != false &&
            quote?['can_purchase'] != false;
        final showInstallment =
            ready &&
            _quotedCoupon.isEmpty &&
            quote != null &&
            _InstallmentOffer.fromQuote(quote, widget.summary) != null;
        final canApplyCoupon =
            item['is_free'] != true &&
            quote?['is_free'] != true &&
            arenaMap(item['campaign']).isEmpty &&
            arenaMap(quote?['campaign']).isEmpty;

        return AlertDialog(
          actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
          buttonPadding: const EdgeInsets.symmetric(horizontal: 4),
          actionsOverflowButtonSpacing: 8,
          scrollable: true,
          title: Text(_rowName(item)),
          content: SizedBox(
            width: 460,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.domain, style: _detailStyle),
                const SizedBox(height: 14),
                if (loading) const LinearProgressIndicator(),
                if (snapshot.hasError) ...[
                  Text(
                    snapshot.error is ArenaException
                        ? snapshot.error.toString()
                        : 'Could not load the purchase quote.',
                    style: const TextStyle(color: AppColors.error),
                  ),
                  TextButton(
                    onPressed: _applyCoupon,
                    child: const Text('Retry quote'),
                  ),
                ] else if (quote != null) ...[
                  _buildPriceSummary(quote, expected),
                  if (!applied)
                    const Text(
                      'Apply the edited coupon to update your total.',
                      style: _detailStyle,
                    ),
                  if (quote['can_afford'] == false)
                    const Text(
                      'Your wallet balance is too low.',
                      style: TextStyle(color: AppColors.error),
                    ),
                  if (quote['can_purchase'] == false)
                    Text(
                      _firstText([
                        quote['blocked_reason'],
                        'This purchase is unavailable.',
                      ]),
                      style: const TextStyle(color: AppColors.error),
                    ),
                  if (!loading &&
                      (total == null ||
                          total < 0 ||
                          expected == null ||
                          expected < 0))
                    const Text(
                      'The quote is missing a price.',
                      style: TextStyle(color: AppColors.error),
                    ),
                ],
                if (canApplyCoupon) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _coupon,
                    enabled: !loading,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _applyCoupon(),
                    decoration: InputDecoration(
                      labelText: 'Coupon code (optional)',
                      suffixIcon: TextButton(
                        onPressed: loading ? null : _applyCoupon,
                        child: const Text('Apply'),
                      ),
                    ),
                  ),
                ],
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const Text('Description', style: _headingStyle),
                  const SizedBox(height: 8),
                  _ArenaDescription(description),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            if (showInstallment)
              OutlinedButton(
                onPressed: () =>
                    Navigator.pop(context, (quote: quote, installment: true)),
                child: const Text('Pay Small-Small'),
              ),
            FilledButton(
              style: _arenaButtonStyle,
              onPressed: canBuy
                  ? () => Navigator.pop(context, (
                      quote: quote!,
                      installment: false,
                    ))
                  : null,
              child: Text(label),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPriceSummary(ArenaData quote, num? base) {
    final vat = arenaNumber(quote['vat_amount']);
    final percent = arenaNumber(widget.summary['vat_percentage']);
    final beforeVat = arenaNumber(quote['amount_before_vat']);
    final coupon = arenaMap(quote['coupon']);
    final discount =
        arenaNumber(coupon['discount']) ??
        (base == null || beforeVat == null ? null : base - beforeVat);
    final total = arenaNumber(quote['total_amount']);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Price summary', style: _headingStyle),
            if (base != null) _priceRow('Base price', _money(base)),
            if (discount != null && discount > 0)
              _priceRow('Coupon discount', '−${_money(discount)}'),
            if (vat != null)
              _priceRow(
                percent != null && vat > 0
                    ? 'VAT (${NumberFormat.decimalPattern().format(percent)}%)'
                    : 'VAT',
                _money(vat),
              ),
            if (total != null) ...[
              const Divider(),
              _priceRow('Total', _money(total), emphasized: true),
            ],
            if (arenaText(coupon['code']).isNotEmpty)
              Text('Coupon applied: ${coupon['code']}', style: _detailStyle),
          ],
        ),
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool emphasized = false}) =>
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: emphasized ? _headingStyle : _detailStyle,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: emphasized ? _headingStyle : null,
              ),
            ),
          ],
        ),
      );
}
