import 'package:autobiz_app/const/app_colors.dart';
import 'package:flutter/material.dart';

class AuthHeaderIcon extends StatelessWidget {
  const AuthHeaderIcon(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 64,
      height: 64,
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(
        gradient: AppColors.brandGradient,
        shape: BoxShape.circle,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppColors.brandWash,
          shape: BoxShape.circle,
        ),
        child: Center(child: Icon(icon, size: 32, color: AppColors.link)),
      ),
    ),
  );
}
