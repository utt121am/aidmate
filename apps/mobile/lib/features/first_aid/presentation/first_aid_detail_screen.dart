import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_scroll_effects.dart';
import '../../../core/widgets/app_cards.dart';
import '../../../core/widgets/category_artwork.dart';
import '../../../shared/providers/app_providers.dart';
import '../domain/first_aid_guide.dart';
import 'emergency_category_style.dart';

class FirstAidDetailScreen extends ConsumerStatefulWidget {
  const FirstAidDetailScreen({super.key, required this.guideId});
  final String guideId;

  @override
  ConsumerState<FirstAidDetailScreen> createState() => _FirstAidDetailScreenState();
}

class _FirstAidDetailScreenState extends ConsumerState<FirstAidDetailScreen> {
  final Set<int> _completedSteps = {};
  final _redFlagsKey = GlobalKey();
  final _doKey = GlobalKey();
  final _dontKey = GlobalKey();
  final _stepsKey = GlobalKey();
  final _dispatcherKey = GlobalKey();
  final _waitingKey = GlobalKey();

  void _scrollToSection(GlobalKey key) {
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    HapticFeedback.selectionClick();
    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
      alignment: 0.08,
    );
  }

  Future<void> _copyDispatcherTemplate(BuildContext context, FirstAidGuide guide) async {
    final savedLoc = ref.read(userLocationProvider);
    final locText = savedLoc?.hasCoordinates == true
        ? '${savedLoc!.latitude!.toStringAsFixed(5)}, ${savedLoc.longitude!.toStringAsFixed(5)}'
        : (savedLoc?.label?.isNotEmpty == true ? savedLoc!.label! : '[Enter address / landmark]');
    final text = [
      'AidMate 112 Call Summary (Demo template)',
      'Situation: ${guide.title}',
      'Location: $locText',
      'People affected: [count]',
      'Awake & breathing?: [Yes / No / Unsure]',
      'When started: [time]',
      'Callback number: [phone]',
    ].join('\n');

    await Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.selectionClick();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('112 call summary template copied to clipboard.')),
    );
  }

  Future<void> _openDialer(BuildContext context) async {
    final uri = Uri(scheme: 'tel', path: AppConstants.emergencyNumber);
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the phone dialer on this device.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the phone dialer on this device.')),
        );
      }
    }
  }

  void _toggleStep(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_completedSteps.contains(index)) {
        _completedSteps.remove(index);
      } else {
        _completedSteps.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final guidesAsync = ref.watch(firstAidGuidesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('viewGuide'))),
      body: guidesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateCard(
          message: e.toString(),
          onRetry: () => ref.invalidate(firstAidGuidesProvider),
        ),
        data: (guides) {
          FirstAidGuide? guide;
          for (final g in guides) {
            if (g.id == widget.guideId) {
              guide = g;
              break;
            }
          }
          if (guide == null) {
            return const EmptyState(
              title: 'Guide not found',
              message: 'This demo guide is not available.',
              icon: Icons.search_off_rounded,
            );
          }

          final g = guide;
          final style = styleForEmergencyCategory(g.category);
          final isUrgent = isCriticalEmergencyTopic(g.id);
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final accentFg = isDark ? Color.lerp(style.color, Colors.white, 0.3)! : style.color;
          final heroTop = isDark
              ? Color.alphaBlend(style.color.withValues(alpha: 0.22), AppColors.darkSurface)
              : style.lightBg;
          final heroBottom = isDark ? AppColors.darkSurface : Colors.white;
          final surface = isDark ? AppColors.darkSurface : Colors.white;
          final surfaceMuted = isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted;
          final border = isDark ? AppColors.darkBorder : AppColors.border;
          final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
          final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
          final doneCount = _completedSteps.where((i) => i < g.steps.length).length;
          final progress = g.steps.isEmpty ? 0.0 : doneCount / g.steps.length;

          return AnimatedScrollEffects(
            accentColors: [
              isUrgent ? AppColors.emergency : style.color,
              style.color,
              AppColors.primary,
            ],
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                // Category Hero Card
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [heroTop, heroBottom],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(
                      color: isDark ? style.color.withValues(alpha: 0.4) : style.border,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isDark ? AppColors.darkShadow : style.color.withValues(alpha: 0.1),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CategoryArtwork(
                            category: g.category,
                            fallbackIcon: style.icon,
                            fallbackColor: accentFg,
                            fallbackBg: style.color.withValues(alpha: isDark ? 0.24 : 0.14),
                            size: 68,
                            borderRadius: 20,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    const DemoPill(label: 'Demo content'),
                                    if (isUrgent)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: isDark ? AppColors.darkEmergencySoft : AppColors.emergencySoft,
                                          borderRadius: BorderRadius.circular(999),
                                          border: Border.all(
                                            color: AppColors.emergency.withValues(alpha: isDark ? 0.5 : 0.28),
                                          ),
                                        ),
                                        child: Text(
                                          'Urgent',
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: isDark ? AppColors.darkEmergency : AppColors.emergency,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 11,
                                              ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: style.color.withValues(alpha: isDark ? 0.24 : 0.12),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    g.category,
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: accentFg,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(g.title, style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 6),
                      Text(
                        g.summary,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: textSecondary),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 260.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
                const SizedBox(height: 14),

                // Quick Actions Strip
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionChipButton(
                        icon: Icons.call_rounded,
                        label: 'Call 112',
                        color: AppColors.emergency,
                        filled: true,
                        onTap: () => _openDialer(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _QuickActionChipButton(
                        icon: Icons.local_hospital_outlined,
                        label: 'Hospital',
                        color: const Color(0xFF2563EB),
                        onTap: () => context.push(Routes.hospitals),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _QuickActionChipButton(
                        icon: Icons.support_agent_rounded,
                        label: 'Ask AI',
                        color: AppColors.primary,
                        onTap: () => context.go(Routes.assistant),
                      ),
                    ),
                  ],
                ).animate(delay: 60.ms).fadeIn(duration: 250.ms).slideY(begin: 0.04, end: 0, curve: Curves.easeOutCubic),
                const SizedBox(height: 12),

                // Quick Jump Section Chips
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      if (g.redFlags.isNotEmpty)
                        _JumpChip(
                          label: 'Warning signs',
                          icon: Icons.warning_amber_rounded,
                          color: AppColors.emergency,
                          onTap: () => _scrollToSection(_redFlagsKey),
                        ),
                      if (g.doList.isNotEmpty)
                        _JumpChip(
                          label: 'What to do',
                          icon: Icons.check_circle_outline_rounded,
                          color: AppColors.primary,
                          onTap: () => _scrollToSection(_doKey),
                        ),
                      if (g.dontList.isNotEmpty)
                        _JumpChip(
                          label: 'What NOT to do',
                          icon: Icons.block_rounded,
                          color: const Color(0xFFE11D48),
                          onTap: () => _scrollToSection(_dontKey),
                        ),
                      _JumpChip(
                        label: 'Steps',
                        icon: Icons.checklist_rounded,
                        color: style.color,
                        onTap: () => _scrollToSection(_stepsKey),
                      ),
                      if (g.tellDispatcher.isNotEmpty)
                        _JumpChip(
                          label: '112 Info',
                          icon: Icons.record_voice_over_outlined,
                          color: const Color(0xFF2563EB),
                          onTap: () => _scrollToSection(_dispatcherKey),
                        ),
                      if (g.whileWaiting.isNotEmpty)
                        _JumpChip(
                          label: 'While waiting',
                          icon: Icons.schedule_rounded,
                          color: const Color(0xFF0F766E),
                          onTap: () => _scrollToSection(_waitingKey),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                InfoBanner(
                  message: g.warning,
                  icon: Icons.warning_amber_rounded,
                  color: const Color(0xFF9A5A00),
                  background: const Color(0xFFFFF8EF),
                ).animate(delay: 90.ms).fadeIn(duration: 260.ms),

                // Red Flags — Call 112 Immediately
                if (g.redFlags.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Container(
                    key: _redFlagsKey,
                    child: _GuideSectionCard(
                      title: 'When to call 112 immediately',
                      subtitle: 'Demo warning signs — seek urgent professional help.',
                      icon: Icons.emergency_rounded,
                      color: AppColors.emergency,
                      lightBg: const Color(0xFFFFF1F2),
                      lightBorder: const Color(0xFFFECDD3),
                      itemIcon: Icons.priority_high_rounded,
                      items: g.redFlags,
                    ),
                  ).animate(delay: 100.ms).fadeIn(duration: 260.ms).slideY(begin: 0.04, end: 0, curve: Curves.easeOutCubic),
                ],

                // What to DO
                if (g.doList.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    key: _doKey,
                    child: _GuideSectionCard(
                      title: 'What to do (demo)',
                      subtitle: 'General safety & help-seeking placeholders.',
                      icon: Icons.check_circle_rounded,
                      color: AppColors.primary,
                      lightBg: const Color(0xFFECFDF5),
                      lightBorder: const Color(0xFFA7F3D0),
                      itemIcon: Icons.check_rounded,
                      items: g.doList,
                    ),
                  ).animate(delay: 120.ms).fadeIn(duration: 260.ms).slideY(begin: 0.04, end: 0, curve: Curves.easeOutCubic),
                ],

                // What NOT to DO
                if (g.dontList.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    key: _dontKey,
                    child: _GuideSectionCard(
                      title: 'What NOT to do (demo)',
                      subtitle: 'General cautions while awaiting professional care.',
                      icon: Icons.block_rounded,
                      color: const Color(0xFFE11D48),
                      lightBg: const Color(0xFFFFF1F2),
                      lightBorder: const Color(0xFFFECDD3),
                      itemIcon: Icons.close_rounded,
                      items: g.dontList,
                    ),
                  ).animate(delay: 140.ms).fadeIn(duration: 260.ms).slideY(begin: 0.04, end: 0, curve: Curves.easeOutCubic),
                ],

                const SizedBox(height: 22),

                // Interactive Steps Header + Progress
                Container(
                  key: _stepsKey,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Steps (sample)', style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 2),
                            Text(
                              'Tap a step to mark it complete.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: doneCount == g.steps.length && g.steps.isNotEmpty
                              ? (isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft)
                              : surfaceMuted,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: doneCount == g.steps.length && g.steps.isNotEmpty
                                ? (isDark ? AppColors.darkPrimary : AppColors.primary)
                                : border,
                          ),
                        ),
                        child: Text(
                          '$doneCount / ${g.steps.length} done',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: doneCount == g.steps.length && g.steps.isNotEmpty
                                    ? (isDark ? AppColors.darkPrimary : AppColors.primaryDark)
                                    : textPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 6,
                    color: isDark ? AppColors.darkSurfaceMuted : AppColors.mint,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: progress),
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => FractionallySizedBox(
                          widthFactor: value,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [style.color, AppColors.primary],
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Interactive Step Cards
                ...g.steps.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final stepText = entry.value;
                  final isDone = _completedSteps.contains(idx);
                  final stepBg = isDone
                      ? (isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft)
                      : surface;
                  final stepBorder = isDone
                      ? (isDark ? AppColors.darkPrimary.withValues(alpha: 0.6) : AppColors.primary.withValues(alpha: 0.5))
                      : border;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      child: InkWell(
                        onTap: () => _toggleStep(idx),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: stepBg,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                            border: Border.all(color: stepBorder),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: isDone
                                      ? (isDark ? AppColors.darkPrimary : AppColors.primary)
                                      : style.color.withValues(alpha: isDark ? 0.22 : 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: isDone
                                      ? const Icon(Icons.check_rounded, size: 17, color: Colors.white)
                                      : Text(
                                          '${idx + 1}',
                                          style: TextStyle(
                                            color: accentFg,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  stepText,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: isDone ? textSecondary : textPrimary,
                                        decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ).animate(delay: (110 + idx * 50).ms).fadeIn(duration: 240.ms).slideX(begin: 0.04, end: 0, curve: Curves.easeOutCubic);
                }),

                // What to tell the 112 operator
                if (g.tellDispatcher.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    key: _dispatcherKey,
                    child: _GuideSectionCard(
                      title: 'What to tell the 112 operator',
                      subtitle: 'Have these details ready when you call.',
                      icon: Icons.record_voice_over_rounded,
                      color: const Color(0xFF2563EB),
                      lightBg: const Color(0xFFEFF6FF),
                      lightBorder: const Color(0xFFBFDBFE),
                      itemIcon: Icons.chevron_right_rounded,
                      items: g.tellDispatcher,
                      trailingAction: TextButton.icon(
                        onPressed: () => _copyDispatcherTemplate(context, g),
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: const Text('Copy template'),
                      ),
                    ),
                  ),
                ],

                // While waiting for help
                if (g.whileWaiting.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    key: _waitingKey,
                    child: _GuideSectionCard(
                      title: 'While waiting for help',
                      subtitle: 'Calm next steps until responders arrive.',
                      icon: Icons.schedule_rounded,
                      color: const Color(0xFF0F766E),
                      lightBg: const Color(0xFFF0FDFA),
                      lightBorder: const Color(0xFF99F6E4),
                      itemIcon: Icons.arrow_right_rounded,
                      items: g.whileWaiting,
                    ),
                  ),
                ],

                // Helpful items to keep handy
                if (g.itemsToKeepHandy.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _GuideSectionCard(
                    title: 'Helpful items to keep handy',
                    subtitle: 'Only if safe and quickly reachable.',
                    icon: Icons.inventory_2_outlined,
                    color: const Color(0xFFD97706),
                    lightBg: const Color(0xFFFFFBEB),
                    lightBorder: const Color(0xFFFDE68A),
                    itemIcon: Icons.fiber_manual_record,
                    compactBullet: true,
                    items: g.itemsToKeepHandy,
                  ),
                ],

                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: surfaceMuted,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Source & review', style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 10),
                      _MetaRow(icon: Icons.source_outlined, label: l10n.t('source'), value: g.sourceName),
                      _MetaRow(icon: Icons.verified_user_outlined, label: l10n.t('reviewedBy'), value: g.reviewedBy),
                      _MetaRow(icon: Icons.schedule_outlined, label: l10n.t('lastReviewed'), value: g.reviewedAt),
                    ],
                  ),
                ).animate(delay: 220.ms).fadeIn(duration: 260.ms).slideY(begin: 0.04, end: 0, curve: Curves.easeOutCubic),
                const SizedBox(height: 14),
                const InfoBanner(
                  message: 'If this is a life-threatening emergency, call 112 (India) or your local emergency number immediately.',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _JumpChip extends StatelessWidget {
  const _JumpChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? Color.lerp(color, Colors.white, 0.28)! : color;
    final bg = isDark
        ? Color.alphaBlend(color.withValues(alpha: 0.16), AppColors.darkSurface)
        : Colors.white;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: color.withValues(alpha: isDark ? 0.38 : 0.28)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: fg),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GuideSectionCard extends StatelessWidget {
  const _GuideSectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.lightBg,
    required this.lightBorder,
    required this.itemIcon,
    required this.items,
    this.compactBullet = false,
    this.trailingAction,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color lightBg;
  final Color lightBorder;
  final IconData itemIcon;
  final List<String> items;
  final bool compactBullet;
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? Color.lerp(color, Colors.white, 0.3)! : color;
    final bgTop = isDark
        ? Color.alphaBlend(color.withValues(alpha: 0.16), AppColors.darkSurface)
        : lightBg;
    final bgBottom = isDark ? AppColors.darkSurface : Colors.white;
    final border = isDark ? color.withValues(alpha: 0.34) : lightBorder;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [bgTop, bgBottom],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.24 : 0.13),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: fg, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    margin: const EdgeInsets.only(top: 1),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: isDark ? 0.22 : 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      itemIcon,
                      size: compactBullet ? 8 : 14,
                      color: fg,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (trailingAction != null) ...[
            const SizedBox(height: 2),
            Align(
              alignment: Alignment.centerLeft,
              child: trailingAction!,
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickActionChipButton extends StatelessWidget {
  const _QuickActionChipButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = filled
        ? color
        : (isDark ? AppColors.darkSurface : Colors.white);
    final fg = filled
        ? Colors.white
        : (isDark ? Color.lerp(color, Colors.white, 0.25)! : color);
    final border = filled
        ? color
        : color.withValues(alpha: isDark ? 0.45 : 0.3);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Ink(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: fg),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 8),
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
