import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

/// Shared pull-to-refresh wrapper styled for AidMate's Bright & Dark themes.
class AidMateRefreshIndicator extends StatelessWidget {
  const AidMateRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.color,
    this.edgeOffset = 0,
    this.displacement = 44,
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final Color? color;
  final double edgeOffset;
  final double displacement;

  Future<void> _handleRefresh() async {
    HapticFeedback.mediumImpact();
    await onRefresh();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final indicatorColor = color ?? (isDark ? AppColors.darkPrimary : AppColors.primary);
    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      color: indicatorColor,
      backgroundColor: surfaceColor,
      strokeWidth: 2.6,
      displacement: displacement,
      edgeOffset: edgeOffset,
      child: child,
    );
  }
}

/// Physics ensuring pull-to-refresh works smoothly even when content is short.
const ScrollPhysics aidMateRefreshPhysics = AlwaysScrollableScrollPhysics(
  parent: BouncingScrollPhysics(),
);
