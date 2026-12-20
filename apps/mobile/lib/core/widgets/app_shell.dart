import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/providers/app_providers.dart';
import '../localization/app_localizations.dart';
import '../router/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class _NavTabItem {
  const _NavTabItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.lightAccent,
    required this.darkAccent,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final Color lightAccent;
  final Color darkAccent;
}

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.child});
  final Widget child;

  static const _tabs = ShellTabTransitionTracker.tabs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex = ShellTabTransitionTracker.indexForLocation(location);
    final config = ref.watch(appConfigProvider);
    final demoBannerDismissed = ref.watch(demoBannerDismissedProvider);
    final showDemoBanner = config.showDemoBanner && !demoBannerDismissed;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final demoBg = isDark ? const Color(0xFF2B2113) : const Color(0xFFFFF3E8);
    final demoBorder = isDark ? const Color(0xFF56401F) : const Color(0xFFF4D7B5);
    final demoFg = isDark ? const Color(0xFFF5C16C) : const Color(0xFF9A5A00);

    final navItems = [
      _NavTabItem(
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
        label: l10n.t('home'),
        lightAccent: AppColors.primaryDark,
        darkAccent: AppColors.darkPrimary,
      ),
      _NavTabItem(
        icon: Icons.emergency_outlined,
        selectedIcon: Icons.emergency_rounded,
        label: l10n.t('emergency'),
        lightAccent: const Color(0xFFDC2626),
        darkAccent: const Color(0xFFF87171),
      ),
      _NavTabItem(
        icon: Icons.support_agent_outlined,
        selectedIcon: Icons.support_agent_rounded,
        label: l10n.t('assistant'),
        lightAccent: const Color(0xFF0F766E),
        darkAccent: const Color(0xFF2DD4BF),
      ),
      _NavTabItem(
        icon: Icons.medical_services_outlined,
        selectedIcon: Icons.medical_services_rounded,
        label: l10n.t('library'),
        lightAccent: const Color(0xFF2563EB),
        darkAccent: const Color(0xFF60A5FA),
      ),
      _NavTabItem(
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
        label: l10n.t('profile'),
        lightAccent: const Color(0xFF7C3AED),
        darkAccent: const Color(0xFFA78BFA),
      ),
    ];

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOutCubic,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? const [AppColors.darkBackgroundTop, AppColors.darkBackground, Color(0xFF081B14)]
                : const [AppColors.backgroundTop, AppColors.background, Color(0xFFECFBF2)],
            stops: const [0, 0.42, 1],
          ),
        ),
        child: Column(
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: showDemoBanner
                  ? Material(
                      color: demoBg,
                      child: SafeArea(
                        bottom: false,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 4, 4, 4),
                          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: demoBorder))),
                          child: Row(
                            children: [
                              Icon(Icons.science_outlined, size: 16, color: demoFg),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  l10n.t('demoMode'),
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: demoFg,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                              Semantics(
                                button: true,
                                label: 'Dismiss demo notice',
                                child: Tooltip(
                                  message: 'Dismiss demo notice',
                                  child: InkWell(
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      ref.read(demoBannerDismissedProvider.notifier).state = true;
                                    },
                                    borderRadius: BorderRadius.circular(999),
                                    child: Padding(
                                      padding: const EdgeInsets.all(6),
                                      child: Icon(Icons.close_rounded, size: 18, color: demoFg),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : const SizedBox(width: double.infinity, height: 0),
            ),
            Expanded(child: child),
          ],
        ),
      ),
      bottomNavigationBar: _AidMateAnimatedNavBar(
        items: navItems,
        selectedIndex: currentIndex,
        onSelected: (i) {
          if (i == currentIndex) return;
          HapticFeedback.selectionClick();
          ShellTabTransitionTracker.recordNavigationTo(i);
          context.go(_tabs[i]);
        },
      ),
    );
  }
}

class _AidMateAnimatedNavBar extends StatefulWidget {
  const _AidMateAnimatedNavBar({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_NavTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<_AidMateAnimatedNavBar> createState() => _AidMateAnimatedNavBarState();
}

class _AidMateAnimatedNavBarState extends State<_AidMateAnimatedNavBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slideController;
  late double _fromIndex;
  late double _toIndex;
  int? _pressedIndex;

  @override
  void initState() {
    super.initState();
    _fromIndex = widget.selectedIndex.toDouble();
    _toIndex = widget.selectedIndex.toDouble();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant _AidMateAnimatedNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      // Seamlessly retarget from the pill's current visual midpoint on rapid taps.
      final progress = Curves.easeOutCubic.transform(_slideController.value);
      _fromIndex = _fromIndex + (_toIndex - _fromIndex) * progress;
      _toIndex = widget.selectedIndex.toDouble();
      _slideController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  Color _accentFor(int index, bool isDark) {
    final item = widget.items[index.clamp(0, widget.items.length - 1)];
    return isDark ? item.darkAccent : item.lightAccent;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final navSurface = isDark ? AppColors.darkSurface : Colors.white;
    final navBorder = isDark ? AppColors.darkBorder : AppColors.border;
    final navInactive = isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.4);
    final barHeight = 70.0 + ((textScale - 1.0) * 20.0);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: AnimatedBuilder(
          animation: _slideController,
          builder: (context, _) {
            final t = _slideController.value;
            final colorT = Curves.easeOutCubic.transform(t);
            final fromColor = _accentFor(_fromIndex.round(), isDark);
            final toColor = _accentFor(_toIndex.round(), isDark);
            final activeColor = Color.lerp(fromColor, toColor, colorT) ?? toColor;

            final fastT = const Interval(0.0, 0.72, curve: Curves.easeOutCubic).transform(t);
            final slowT = const Interval(0.16, 1.0, curve: Curves.easeOutCubic).transform(t);
            final movingRight = _toIndex >= _fromIndex;
            final leftPos = movingRight
                ? _fromIndex + (_toIndex - _fromIndex) * slowT
                : _fromIndex + (_toIndex - _fromIndex) * fastT;
            final rightPos = movingRight
                ? _fromIndex + (_toIndex - _fromIndex) * fastT
                : _fromIndex + (_toIndex - _fromIndex) * slowT;

            // Gentle liquid compression while stretching across tabs
            final stretchFactor = (rightPos - leftPos).abs().clamp(0.0, 1.0);
            final pillHeight = 36.0 - (stretchFactor * 4.0);

            return Container(
              height: barHeight,
              decoration: BoxDecoration(
                color: navSurface,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: Color.lerp(navBorder, activeColor.withValues(alpha: isDark ? 0.35 : 0.25), 0.45)!,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? AppColors.darkShadow : AppColors.shadow,
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: activeColor.withValues(alpha: isDark ? 0.16 : 0.12),
                    blurRadius: 18,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final itemCount = widget.items.length;
                    final slotWidth = constraints.maxWidth / itemCount;
                    const horizInset = 8.0;
                    final leftPx = (leftPos * slotWidth) + horizInset;
                    final rightPx = ((rightPos + 1.0) * slotWidth) - horizInset;
                    final pillLeft = leftPx.clamp(4.0, constraints.maxWidth - 20.0);
                    final pillWidth = (rightPx - leftPx).clamp(24.0, constraints.maxWidth - pillLeft - 4.0);

                    final baseIndicatorWidth = (slotWidth * 0.44).clamp(18.0, 34.0);
                    final indicatorWidth = baseIndicatorWidth + (stretchFactor * 14.0);
                    final centerPx = ((leftPos + rightPos + 1.0) * 0.5) * slotWidth;
                    final indicatorLeft = (centerPx - indicatorWidth / 2).clamp(
                      8.0,
                      constraints.maxWidth - indicatorWidth - 8.0,
                    );

                    return Stack(
                      children: [
                        // Gliding top glowing bar indicator
                        Positioned(
                          top: 0,
                          left: indicatorLeft,
                          child: Container(
                            width: indicatorWidth,
                            height: 3.5,
                            decoration: BoxDecoration(
                              color: activeColor,
                              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(999)),
                              boxShadow: [
                                BoxShadow(
                                  color: activeColor.withValues(alpha: 0.45),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Elastic liquid sliding pill behind active icon
                        Positioned(
                          top: 7 + ((36.0 - pillHeight) * 0.5),
                          left: pillLeft,
                          child: Container(
                            width: pillWidth,
                            height: pillHeight,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  activeColor.withValues(alpha: isDark ? 0.28 : 0.16),
                                  activeColor.withValues(alpha: isDark ? 0.18 : 0.1),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: activeColor.withValues(alpha: isDark ? 0.35 : 0.2),
                              ),
                            ),
                          ),
                        ),
                        // Interactive nav items row
                        Row(
                          children: List.generate(itemCount, (index) {
                            final item = widget.items[index];
                            final selected = index == widget.selectedIndex;
                            final itemAccent = _accentFor(index, isDark);
                            final pressed = _pressedIndex == index;

                            return Expanded(
                              child: Semantics(
                                button: true,
                                selected: selected,
                                label: item.label,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTapDown: (_) => setState(() => _pressedIndex = index),
                                  onTapUp: (_) => setState(() => _pressedIndex = null),
                                  onTapCancel: () => setState(() => _pressedIndex = null),
                                  onTap: () => widget.onSelected(index),
                                  child: AnimatedScale(
                                    scale: pressed ? 0.88 : 1.0,
                                    duration: const Duration(milliseconds: 120),
                                    curve: Curves.easeOutCubic,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 5),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            height: 34,
                                            child: Center(
                                              child: AnimatedScale(
                                                scale: selected ? 1.12 : 1.0,
                                                duration: const Duration(milliseconds: 280),
                                                curve: Curves.easeOutBack,
                                                child: AnimatedSwitcher(
                                                  duration: const Duration(milliseconds: 240),
                                                  switchInCurve: Curves.easeOutBack,
                                                  switchOutCurve: Curves.easeInCubic,
                                                  transitionBuilder: (child, anim) => FadeTransition(
                                                    opacity: anim,
                                                    child: ScaleTransition(
                                                      scale: Tween<double>(begin: 0.72, end: 1.0).animate(anim),
                                                      child: child,
                                                    ),
                                                  ),
                                                  child: Icon(
                                                    selected ? item.selectedIcon : item.icon,
                                                    key: ValueKey('nav-icon-$index-$selected'),
                                                    size: 23,
                                                    color: selected ? itemAccent : navInactive,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 1),
                                          AnimatedSlide(
                                            offset: selected ? Offset.zero : const Offset(0, 0.08),
                                            duration: const Duration(milliseconds: 260),
                                            curve: Curves.easeOutCubic,
                                            child: AnimatedDefaultTextStyle(
                                              duration: const Duration(milliseconds: 240),
                                              curve: Curves.easeOutCubic,
                                              style: TextStyle(
                                                fontSize: selected ? 11.5 : 11,
                                                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                                                color: selected ? itemAccent : navInactive,
                                                letterSpacing: selected ? 0.1 : 0,
                                              ),
                                              child: Text(
                                                item.label,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
