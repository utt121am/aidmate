import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 40,
  });

  final double size;

  static const String assetPath = 'assets/images/logo.png';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: 'AidMate logo',
      image: true,
      child: Image.asset(
        assetPath,
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (context, _, __) => Icon(
          Icons.health_and_safety_rounded,
          color: isDark ? AppColors.darkPrimary : AppColors.primary,
          size: size * 0.85,
        ),
      ),
    );
  }
}
