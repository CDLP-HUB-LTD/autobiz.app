import 'package:flutter/material.dart';

class AppColors {
  // AutoBiz landing page palette.
  static const ink = Color(0xFF0B0D14);
  static const primary = ink;
  static const secondary = Color(0xFF1B1F2B);
  static const cyan = Color(0xFF22D3EE);
  static const violet = Color(0xFF7C5CFF);
  static const pink = Color(0xFFE879F9);
  static const background = Color(0xFFF6F5F1);
  static const cardBackground = Color(0xFFEFEDE6);
  static const textPrimary = ink;
  static const textSecondary = Color(0xFF5D6475);
  static const border = Color(0xFFDDDCDA);
  static const success = Color(0xFF087856);
  static const error = Color(0xFFB42336);

  // Deeper violet for small text on white and paper.
  static const link = Color(0xFF593BD1);
  static const primarySoft = Color(0xFFEFEBFF);
  static const brandGradient = LinearGradient(
    begin: Alignment(-1, -0.577),
    end: Alignment(1, 0.577),
    colors: [cyan, violet, pink],
    stops: [0, 0.55, 1],
  );
  static final brandWash = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      for (final color in brandGradient.colors)
        Color.lerp(Colors.white, color, 0.20)!,
    ],
    stops: brandGradient.stops,
  );
  static final walletGradient = LinearGradient(
    colors: [
      ink,
      for (final color in brandGradient.colors) Color.lerp(ink, color, 0.27)!,
    ],
  );
}
