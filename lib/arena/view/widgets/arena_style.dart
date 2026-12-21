part of '../arena_screen.dart';

const _headingStyle = TextStyle(
  color: AppColors.textPrimary,
  fontSize: 16,
  fontWeight: FontWeight.w600,
);

const _detailStyle = TextStyle(color: AppColors.textSecondary);

const _arenaActionGap = SizedBox(height: 8);

Widget _scaffold(
  BuildContext context, {
  required String title,
  required Widget body,
}) => Scaffold(
  backgroundColor: AppColors.background,
  appBar: AppBar(title: Text(title)),
  body: Theme(
    data: Theme.of(context).copyWith(
      colorScheme: Theme.of(context).colorScheme.copyWith(
        primary: AppColors.primary,
        secondaryContainer: AppColors.primarySoft,
        onSecondaryContainer: AppColors.textPrimary,
        surface: Colors.white,
        onSurface: AppColors.textPrimary,
      ),
    ),
    child: body,
  ),
);

Card _arenaCard(Widget child, {Color color = Colors.white}) => Card(
  color: color,
  elevation: 0,
  margin: const EdgeInsets.only(bottom: 8),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(18),
    side: const BorderSide(color: AppColors.border),
  ),
  clipBehavior: Clip.antiAlias,
  child: child,
);

final _arenaButtonStyle = FilledButton.styleFrom(
  backgroundColor: AppColors.primary,
  foregroundColor: Colors.white,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
);

final _arenaTextButtonStyle = TextButton.styleFrom(
  foregroundColor: AppColors.primary,
);

class _ArenaTabs extends StatelessWidget {
  const _ArenaTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.icons,
  });

  final List<String> labels;
  final List<IconData>? icons;
  final int selectedIndex;
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    final tabs = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          for (var index = 0; index < labels.length; index++)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: ChoiceChip(
                avatar: icons == null ? null : Icon(icons![index], size: 18),
                label: Text(labels[index]),
                selected: index == selectedIndex,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                visualDensity: VisualDensity.compact,
                showCheckmark: icons == null,
                onSelected: onSelected == null
                    ? null
                    : (_) => onSelected!(index),
              ),
            ),
        ],
      ),
    );
    if (labels.length < 4) return tabs;
    return Row(
      children: [
        Expanded(child: tabs),
        PopupMenuButton<int>(
          icon: const Icon(Icons.view_list_outlined),
          tooltip: icons == null ? 'All tabs' : 'All Arena sections',
          enabled: onSelected != null,
          initialValue: selectedIndex,
          onSelected: onSelected,
          itemBuilder: (_) => [
            for (var index = 0; index < labels.length; index++)
              PopupMenuItem(value: index, child: Text(labels[index])),
          ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}

class _ArenaLoading extends StatelessWidget {
  const _ArenaLoading();

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator(color: AppColors.primary));
}

bool _usesCompactProductCard(String? type) =>
    type == 'feature' || type == 'vendor' || type == 'mobile_app';

Widget _productCard({
  required String title,
  required String type,
  required String availability,
  required Object? amount,
  required Object? originalAmount,
  required bool recommended,
  required bool upgrade,
  required bool alignActionsRight,
  required List<Widget> actions,
}) {
  final price = arenaNumber(amount);
  final originalPrice = arenaNumber(originalAmount);
  final compact = _usesCompactProductCard(type);
  final prices = [
    if (price != null)
      Text(
        _money(price),
        textAlign: TextAlign.end,
        style: _headingStyle.copyWith(
          fontSize: compact ? 15 : 20,
          color: AppColors.indigoInk,
          letterSpacing: 0,
        ),
      ),
    if (price != null && originalPrice != null && originalPrice > price)
      Text(
        _money(originalPrice),
        textAlign: TextAlign.end,
        style: _detailStyle.copyWith(
          fontSize: 12,
          decoration: TextDecoration.lineThrough,
        ),
      ),
  ];
  final badges = Wrap(
    spacing: 6,
    runSpacing: 4,
    children: [
      _ProductBadge(availability),
      if (recommended) const _ProductBadge('Recommended'),
      if (upgrade) const _ProductBadge('Upgrade'),
    ],
  );
  return _arenaCard(
    Padding(
      padding: EdgeInsets.all(compact ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: compact ? 16 : 20,
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                foregroundColor: AppColors.primary,
                child: Icon(switch (type) {
                  'vendor' => Icons.storefront_outlined,
                  'mobile_app' => Icons.devices_outlined,
                  _ => Icons.extension_outlined,
                }, size: compact ? 18 : 24),
              ),
              SizedBox(width: compact ? 8 : 12),
              Expanded(child: Text(title, style: _headingStyle)),
            ],
          ),
          SizedBox(height: compact ? 6 : 12),
          if (prices.isEmpty)
            badges
          else
            Row(
              children: [
                Expanded(flex: 3, child: badges),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: prices,
                  ),
                ),
              ],
            ),
          if (actions.isNotEmpty) ...[
            _arenaActionGap,
            if (alignActionsRight)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  reverse: true,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: actions,
                  ),
                ),
              )
            else
              Wrap(
                spacing: compact ? 8 : 12,
                runSpacing: compact ? 4 : 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: actions,
              ),
          ],
        ],
      ),
    ),
  );
}

class _ProductBadge extends StatelessWidget {
  const _ProductBadge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.primary.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    ),
  );
}
