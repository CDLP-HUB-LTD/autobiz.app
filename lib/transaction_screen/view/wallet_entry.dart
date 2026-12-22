import 'package:autobiz_app/const/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WalletEntry {
  WalletEntry(this.row);

  final Map<String, dynamic> row;
  late final date = DateTime.tryParse(row['date']?.toString() ?? '')?.toLocal();
  late final title = (row['purpose'] ?? row['beneficiary'] ?? 'Transaction')
      .toString()
      .replaceAll(RegExp(r'\bAutobiz\b'), 'AutoBiz');
  late final id = (row['wt_id'] ?? row['wallet_id'])?.toString();
  late final amount = num.tryParse(
    row['amount']?.toString().replaceAll(RegExp(r'[₦,\s]'), '') ?? '',
  );
  bool get valid => amount?.isFinite == true;

  // Older responses only include a process label. Never guess from a substring.
  late final direction = _direction();
  int _direction() {
    if (!valid || amount == 0) return 0;
    final movement = row['movement']?.toString().trim().toLowerCase();
    if (movement == 'in') return 1;
    if (movement == 'out') return -1;
    final process = row['process']?.toString().trim().toLowerCase() ?? '';
    if (RegExp(r'\b(in|credit)$').hasMatch(process)) return 1;
    if (RegExp(r'\b(out|debit)$').hasMatch(process) || amount! < 0) return -1;
    return 0;
  }

  String get displayAmount {
    if (!valid) return '—';
    final value = NumberFormat.currency(
      symbol: '₦',
      decimalDigits: 2,
    ).format(amount!.abs());
    return switch (direction) {
      1 => '+$value',
      -1 => '−$value',
      _ => value,
    };
  }
}

class WalletEntryTile extends StatelessWidget {
  const WalletEntryTile(this.entry, {super.key, this.showDate = false});
  final WalletEntry entry;
  final bool showDate;

  void _showDetails(BuildContext context) {
    final status = entry.row['status']?.toString().trim();
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Transaction details',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const CloseButton(),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                entry.displayAmount,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              SelectableText(entry.title),
              const Divider(height: 36),
              if (entry.date case final date?)
                _field('Date', DateFormat('d MMM y · HH:mm:ss').format(date)),
              if (status != null && status.isNotEmpty) _field('Status', status),
              if (entry.id case final id?) _field('Transaction ID', id),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 14,
      runSpacing: 4,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        SelectableText(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (entry.direction) {
      1 => (Icons.south_west_rounded, AppColors.success),
      -1 => (Icons.north_east_rounded, AppColors.link),
      _ => (Icons.receipt_long_outlined, AppColors.textSecondary),
    };
    final amount = Text(
      entry.displayAmount,
      style: TextStyle(
        color: switch (entry.direction) {
          1 => AppColors.success,
          -1 => AppColors.error,
          _ => AppColors.ink,
        },
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
    );
    return InkWell(
      onTap: () => _showDetails(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withAlpha(23),
              foregroundColor: color,
              child: Icon(icon, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact =
                      constraints.maxWidth < 220 ||
                      MediaQuery.textScalerOf(context).scale(14) > 16;
                  return Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                letterSpacing: 0,
                              ),
                            ),
                            if (entry.date case final date?)
                              Text(
                                DateFormat(
                                  showDate ? 'd MMM y · HH:mm' : 'HH:mm',
                                ).format(date),
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                  letterSpacing: 0,
                                ),
                              ),
                            if (compact) amount,
                          ],
                        ),
                      ),
                      if (!compact) ...[
                        const SizedBox(width: 8),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: constraints.maxWidth * 0.47,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: amount,
                          ),
                        ),
                      ],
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
}
