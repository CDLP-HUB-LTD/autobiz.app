part of '../arena_screen.dart';

class _InstallmentOffer {
  const _InstallmentOffer({
    required this.minimum,
    required this.minimumTotal,
    required this.total,
    required this.months,
    required this.terms,
    required this.vatRate,
    required this.wallet,
  });

  final num minimum;
  final num minimumTotal;
  final num total;
  final int months;
  final String terms;
  final num vatRate;
  final num? wallet;

  static _InstallmentOffer? fromQuote(ArenaData quote, ArenaData summary) {
    final plan = arenaMap(quote['installment']);
    final minimum = arenaNumber(plan['minimum_first_payment']);
    final minimumTotal = arenaNumber(plan['minimum_first_payment_total']);
    final total = arenaNumber(plan['total_amount']);
    final months = arenaNumber(plan['months']);
    final terms = _firstText([plan['terms'], summary['installment_terms']]);
    if (plan['existing_plan'] != null ||
        minimum == null ||
        minimum <= 0 ||
        minimumTotal == null ||
        minimumTotal < minimum ||
        total == null ||
        total < minimum ||
        months == null ||
        months < 1 ||
        months != months.round() ||
        terms.isEmpty) {
      return null;
    }

    final percentage = arenaNumber(summary['vat_percentage']);
    final taxable =
        minimumTotal > minimum || (arenaNumber(quote['vat_amount']) ?? 0) > 0;
    final rate = !taxable
        ? 0
        : percentage != null && percentage > 0
        ? percentage / 100
        : (minimumTotal - minimum) / minimum;
    return _InstallmentOffer(
      minimum: minimum,
      minimumTotal: minimumTotal,
      total: total,
      months: months.toInt(),
      terms: terms,
      vatRate: rate,
      wallet: arenaNumber(quote['wallet_balance']),
    );
  }

  num dueToday(num payment) => payment == minimum
      ? minimumTotal
      : ((payment * 100).round() + (payment * vatRate * 100).round()) / 100;
}

class _ArenaInstallmentReview extends StatefulWidget {
  const _ArenaInstallmentReview({
    required this.itemName,
    required this.domain,
    required this.offer,
    required this.itemType,
  });

  final String itemName;
  final String domain;
  final _InstallmentOffer offer;
  final String itemType;

  @override
  State<_ArenaInstallmentReview> createState() =>
      _ArenaInstallmentReviewState();
}

class _ArenaInstallmentReviewState extends State<_ArenaInstallmentReview> {
  late String _amount;
  bool _accepted = false;

  @override
  void initState() {
    super.initState();
    _amount = widget.offer.minimum.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    final input = _amount.trim();
    final amount = _installmentAmount(input);
    final valid =
        amount != null && amount >= offer.minimum && amount <= offer.total;
    final due = valid ? offer.dueToday(amount) : null;
    final wallet = offer.wallet;
    final insufficient = due != null && wallet != null && due > wallet;
    final installments = offer.months == 1 ? 'installment' : 'installments';
    final itemLabel = widget.itemType == 'feature' ? 'feature' : 'item';

    return AlertDialog(
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      buttonPadding: const EdgeInsets.symmetric(horizontal: 4),
      actionsOverflowButtonSpacing: 8,
      scrollable: true,
      title: const Text('Pay Small-Small'),
      content: SizedBox(
        width: 460,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.itemName, style: _headingStyle),
            Text(widget.domain, style: _detailStyle),
            const SizedBox(height: 12),
            Text(
              'Pay in ${offer.months} $installments. The first payment activates this $itemLabel.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (value) => setState(() => _amount = value),
              decoration: InputDecoration(
                labelText: 'Pay now (before VAT)',
                prefixText: '₦ ',
                helperText: 'Minimum: ${_money(offer.minimum)}',
                errorText: input.isEmpty || valid
                    ? null
                    : 'Enter an amount from ${_money(offer.minimum)} to ${_money(offer.total)}.',
                errorMaxLines: 3,
              ),
            ),
            const SizedBox(height: 12),
            _panel('Due today', [
              'Plan total before VAT: ${_money(offer.total)}',
              if (due != null) ...[
                'VAT: ${_money(due - amount!)}',
                '${amount == offer.minimum ? 'Total' : 'Estimated total'} including VAT: ${_money(due)}',
              ],
              if (insufficient)
                'Your wallet balance is too low for this payment.',
            ]),
            const Text('Plan terms', style: _headingStyle),
            const SizedBox(height: 6),
            _ArenaDescription(offer.terms),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _accepted,
              onChanged: (value) => setState(() => _accepted = value == true),
              title: const Text(
                'I understand and agree to the Pay Small-Small terms.',
              ),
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
          onPressed: _accepted && valid && !insufficient
              ? () => Navigator.pop(context, amount)
              : null,
          child: const Text('Start Plan'),
        ),
      ],
    );
  }
}
