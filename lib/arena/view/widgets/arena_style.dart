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
  margin: const EdgeInsets.only(bottom: 12),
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
  minimumSize: const Size(72, 46),
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
  shape: const StadiumBorder(),
);

final _arenaTextButtonStyle = TextButton.styleFrom(
  foregroundColor: AppColors.primary,
);

class _ArenaTabs extends StatefulWidget {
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
  State<_ArenaTabs> createState() => _ArenaTabsState();
}

class _ArenaTabsState extends State<_ArenaTabs> {
  final _selected = GlobalKey();
  void _revealSelection() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final selected = _selected.currentContext;
      if (selected != null) Scrollable.ensureVisible(selected, alignment: .5);
    });
  }

  @override
  void initState() {
    super.initState();
    _revealSelection();
  }

  @override
  void didUpdateWidget(_ArenaTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) _revealSelection();
  }

  @override
  Widget build(BuildContext context) {
    final labels = widget.labels;
    final icons = widget.icons;
    final selectedIndex = widget.selectedIndex;
    final onSelected = widget.onSelected;
    final tabs = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          for (var index = 0; index < labels.length; index++)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              key: index == selectedIndex ? _selected : null,
              child: ChoiceChip(
                avatar: icons == null ? null : Icon(icons[index], size: 18),
                label: Text(labels[index]),
                selected: index == selectedIndex,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                shape: const StadiumBorder(),
                selectedColor: AppColors.link,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: index == selectedIndex
                      ? AppColors.link
                      : AppColors.border,
                ),
                iconTheme: IconThemeData(
                  color: index == selectedIndex
                      ? Colors.white
                      : AppColors.textSecondary,
                ),
                labelStyle: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: index == selectedIndex
                      ? Colors.white
                      : AppColors.textSecondary,
                ),
                showCheckmark: false,
                onSelected: onSelected == null
                    ? null
                    : (_) => onSelected(index),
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
          icon: const Icon(Icons.grid_view_rounded, color: AppColors.link),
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
  required Widget? detailsAction,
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
          color: AppColors.ink,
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
                backgroundColor: AppColors.primarySoft,
                foregroundColor: AppColors.link,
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
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              badges,
              if (prices.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: prices,
                ),
            ],
          ),
          if (detailsAction != null || actions.isNotEmpty) ...[
            const Divider(height: 22, color: AppColors.border),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 6,
              children: [
                if (detailsAction != null)
                  Flexible(flex: 30, child: detailsAction),
                for (final action in actions)
                  Flexible(
                    flex: action is OutlinedButton ? 44 : 26,
                    child: action,
                  ),
              ],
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
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.link,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

Widget _reviewDialog(
  BuildContext context, {
  required Widget title,
  required Widget content,
  required List<Widget> actions,
}) {
  final visibleHeight =
      MediaQuery.sizeOf(context).height -
      MediaQuery.viewInsetsOf(context).bottom;
  final pinActions =
      visibleHeight > 440 && MediaQuery.textScalerOf(context).scale(14) < 20;
  final footer = SizedBox(
    width: 460,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: actions.reversed.toList(),
    ),
  );
  return AlertDialog(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
    titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 4,
          width: 48,
          decoration: BoxDecoration(
            gradient: AppColors.brandGradient,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 12),
        title,
      ],
    ),
    titleTextStyle: _headingStyle.copyWith(
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
    scrollable: true,
    contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        content,
        if (!pinActions) ...[const SizedBox(height: 16), footer],
      ],
    ),
    actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
    actions: pinActions ? [footer] : null,
  );
}
