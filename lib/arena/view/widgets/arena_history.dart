part of '../arena_screen.dart';

String _displayName(String text) =>
    text.replaceAll(RegExp(r'\bAutobiz\b'), 'AutoBiz');

String _displayTime(String text) {
  final date = DateTime.tryParse(text);
  if (date == null) return text;
  return DateFormat(
    text.length == 10 ? 'd MMM y' : 'd MMM y · HH:mm',
  ).format(date.toLocal());
}

class _PurchaseCard extends StatelessWidget {
  const _PurchaseCard(this.row, this.openDetails);
  final ArenaData row;
  final VoidCallback? openDetails;

  @override
  Widget build(BuildContext context) {
    final status = arenaText(row['status']);
    final source = arenaText(row['source_label']);
    final date = _displayTime(arenaText(row['purchased_at']));
    final amount = arenaNumber(row['amount']);
    final active = status.toLowerCase() == 'active';
    final before = arenaNumber(row['balance_before']);
    final after = arenaNumber(row['balance_after']);
    return _arenaCard(
      InkWell(
        onTap: openDetails,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primarySoft,
                    foregroundColor: AppColors.link,
                    child: Icon(Icons.receipt_long_outlined, size: 19),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _displayName(
                            _rowName(row).isEmpty ? 'Purchase' : _rowName(row),
                          ),
                          style: _headingStyle,
                        ),
                        if (source.isNotEmpty)
                          Text(
                            _displayName(source),
                            style: _detailStyle.copyWith(fontSize: 13),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (amount != null)
                    Text(
                      _money(amount),
                      style: _headingStyle.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  if (status.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color:
                            (active
                                    ? AppColors.success
                                    : AppColors.textSecondary)
                                .withValues(alpha: .09),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: active
                              ? AppColors.success
                              : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              if (before != null || after != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    [
                      if (before != null) 'Before ${_money(before)}',
                      if (after != null) 'After ${_money(after)}',
                    ].join('  →  '),
                    style: _detailStyle.copyWith(fontSize: 13),
                  ),
                ),
              if (date.isNotEmpty || openDetails != null) ...[
                const Divider(height: 18, color: AppColors.border),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        date,
                        style: _detailStyle.copyWith(fontSize: 12),
                      ),
                    ),
                    if (openDetails != null)
                      TextButton(
                        onPressed: openDetails,
                        child: const Text('View details'),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
