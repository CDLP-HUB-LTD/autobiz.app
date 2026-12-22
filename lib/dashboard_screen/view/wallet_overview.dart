import 'package:autobiz_app/const/app_colors.dart';
import 'package:flutter/material.dart';

class WalletOverview extends StatefulWidget {
  const WalletOverview({
    super.key,
    required this.balance,
    required this.spent,
    required this.onFund,
  });

  final String balance;
  final String spent;
  final VoidCallback onFund;

  @override
  State<WalletOverview> createState() => _WalletOverviewState();
}

class _WalletOverviewState extends State<WalletOverview> {
  bool _hidden = false;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: CustomPaint(
      painter: const _WalletArtwork(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Flexible(
                  child: Text(
                    'Wallet balance',
                    style: TextStyle(
                      color: Color(0xFFE1E3F0),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: _hidden ? 'Show balance' : 'Hide balance',
                  onPressed: () => setState(() => _hidden = !_hidden),
                  icon: Icon(
                    _hidden
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 19,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            FractionallySizedBox(
              widthFactor: 0.76,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  _hidden ? '••••••' : widget.balance,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 35,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    letterSpacing: -1.25,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 14,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Spent this month',
                        style: TextStyle(
                          color: Color(0xFFCDD0DF),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _hidden ? '••••' : widget.spent,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.ink,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      minimumSize: const Size(0, 42),
                    ),
                    onPressed: widget.onFund,
                    icon: const Icon(Icons.add_rounded, size: 19),
                    label: const Text(
                      'Fund wallet',
                      style: TextStyle(letterSpacing: 0),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// Curves stay on the right edge, leaving the figures on solid ink.
class _WalletArtwork extends CustomPainter {
  const _WalletArtwork();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0.92, -0.35),
          radius: 1.15,
          colors: [Color(0xFF473184), Color(0xFF19203C), AppColors.ink],
        ).createShader(bounds),
    );
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..shader = const LinearGradient(
        colors: [
          Color(0x0022D3EE),
          AppColors.cyan,
          AppColors.violet,
          AppColors.pink,
        ],
        stops: [0.42, 0.7, 0.87, 1],
      ).createShader(bounds);
    for (var i = 0; i < 32; i++) {
      final t = i / 31;
      canvas.drawPath(
        Path()
          ..moveTo(w * (0.39 + t * 0.34), -2)
          ..cubicTo(
            w * (0.78 + 0.02 * t),
            h * (0.08 + t * 0.65),
            w * (0.69 + 0.12 * t),
            h * (0.88 - t * 0.83),
            w + 2,
            h * (0.20 + t * 0.43),
          ),
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(_WalletArtwork oldDelegate) => false;
}
