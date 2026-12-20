import 'package:flutter/material.dart';

class CategoryArtwork extends StatelessWidget {
  const CategoryArtwork({
    super.key,
    required this.category,
    required this.fallbackIcon,
    required this.fallbackColor,
    required this.fallbackBg,
    this.size = 56,
    this.borderRadius = 16,
  });

  final String category;
  final IconData fallbackIcon;
  final Color fallbackColor;
  final Color fallbackBg;
  final double size;
  final double borderRadius;

  static String? assetPathFor(String category) {
    switch (category) {
      case 'Injury':
        return 'assets/illustrations/injury.png';
      case 'Breathing':
        return 'assets/illustrations/breathing.png';
      case 'Heart & Neuro':
        return 'assets/illustrations/heart_neuro.png';
      case 'Environment':
        return 'assets/illustrations/environment.png';
      case 'Bite/Sting':
        return 'assets/illustrations/bite_sting.png';
      case 'Poisoning':
        return 'assets/illustrations/poisoning.png';
      case 'General':
        return 'assets/illustrations/general.png';
      case 'Maternal & Child':
        return 'assets/illustrations/maternal_child.png';
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = assetPathFor(category);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : fallbackColor.withValues(alpha: 0.22);

    return Semantics(
      label: '$category illustration',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: fallbackBg,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: path == null
            ? Icon(fallbackIcon, color: fallbackColor, size: size * 0.5)
            : Image.asset(
                path,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, _, __) => Icon(
                  fallbackIcon,
                  color: fallbackColor,
                  size: size * 0.5,
                ),
              ),
      ),
    );
  }
}

