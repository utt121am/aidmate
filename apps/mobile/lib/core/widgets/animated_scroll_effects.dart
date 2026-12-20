import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/app_colors.dart';

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
  }
}

class AnimatedScrollEffects extends StatefulWidget {
  const AnimatedScrollEffects({
    super.key,
    required this.child,
    this.accentColors = const [Color(0xFF1F8F5F), Color(0xFF2563EB), Color(0xFF7C3AED)],
    this.showBackToTop = true,
    this.backToTopThreshold = 260,
  });

  final Widget child;
  final List<Color> accentColors;
  final bool showBackToTop;
  final double backToTopThreshold;

  @override
  State<AnimatedScrollEffects> createState() => _AnimatedScrollEffectsState();
}

class _AnimatedScrollEffectsState extends State<AnimatedScrollEffects> {
  final ValueNotifier<double> _progress = ValueNotifier<double>(0);
  final ValueNotifier<bool> _showTop = ValueNotifier<bool>(false);
  ScrollPosition? _lastVerticalPosition;

  @override
  void dispose() {
    _progress.dispose();
    _showTop.dispose();
    super.dispose();
  }

  bool _onNotification(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    final metrics = notification.metrics;
    final maxExtent = metrics.maxScrollExtent;
    final pixels = metrics.pixels.clamp(0.0, maxExtent <= 0 ? 0.0 : maxExtent);
    final nextProgress = maxExtent <= 0 ? 0.0 : (pixels / maxExtent).clamp(0.0, 1.0);
    final shouldShow = pixels > widget.backToTopThreshold;
    final ctx = notification.context;
    if (ctx != null) {
      final scrollable = Scrollable.maybeOf(ctx);
      if (scrollable != null) {
        _lastVerticalPosition = scrollable.position;
      }
    }

    void apply() {
      if (!mounted) return;
      if ((nextProgress - _progress.value).abs() > 0.002) {
        _progress.value = nextProgress;
      }
      if (shouldShow != _showTop.value) {
        _showTop.value = shouldShow;
      }
    }

    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => apply());
    } else {
      apply();
    }
    return false;
  }

  void _scrollToTop() {
    final pos = _lastVerticalPosition;
    if (pos == null || !pos.hasPixels) return;
    pos.animateTo(
      0,
      duration: const Duration(milliseconds: 460),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return NotificationListener<ScrollNotification>(
      onNotification: _onNotification,
      child: Stack(
        children: [
          widget.child,
          // Animated thin gradient scroll-progress bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: ValueListenableBuilder<double>(
                valueListenable: _progress,
                builder: (context, value, _) {
                  return AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: value > 0.01 ? 1.0 : 0.0,
                    child: SizedBox(
                      height: 3.5,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: value.clamp(0.0, 1.0),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: widget.accentColors),
                              borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                              boxShadow: [
                                BoxShadow(
                                  color: widget.accentColors.first.withValues(alpha: 0.45),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          // Animated Back-to-Top button
          if (widget.showBackToTop)
            Positioned(
              right: 16,
              bottom: 16,
              child: ValueListenableBuilder<bool>(
                valueListenable: _showTop,
                builder: (context, visible, _) {
                  return IgnorePointer(
                    ignoring: !visible,
                    child: AnimatedSlide(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      offset: visible ? Offset.zero : const Offset(0, 0.8),
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutBack,
                        scale: visible ? 1.0 : 0.65,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: visible ? 1.0 : 0.0,
                          child: Material(
                            color: isDark ? AppColors.darkPrimary : AppColors.primaryDark,
                            elevation: 6,
                            shadowColor: Colors.black.withValues(alpha: isDark ? 0.5 : 0.25),
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: _scrollToTop,
                              customBorder: const CircleBorder(),
                              child: SizedBox(
                                width: 44,
                                height: 44,
                                child: Icon(
                                  Icons.keyboard_arrow_up_rounded,
                                  color: isDark ? const Color(0xFF062116) : Colors.white,
                                  size: 26,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
