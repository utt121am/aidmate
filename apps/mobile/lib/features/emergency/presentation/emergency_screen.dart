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
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_cards.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/widgets/category_artwork.dart';
import '../../../core/widgets/transport_sheets.dart';
import '../../../shared/providers/app_providers.dart';
import '../../first_aid/presentation/emergency_category_style.dart';

class EmergencyScreen extends ConsumerWidget {
  const EmergencyScreen({super.key});

  Future<void> _openDialer(BuildContext context) async {
    final uri = Uri(scheme: 'tel', path: AppConstants.emergencyNumber);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open the phone dialer on this device.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final guides = ref.watch(firstAidGuidesProvider).asData?.value ?? const [];
    final counts = <String, int>{};
    for (final g in guides) {
      counts[g.category] = (counts[g.category] ?? 0) + 1;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l10n.t('emergency'))),
      body: SafeArea(
        child: AnimatedScrollEffects(
          accentColors: const [Color(0xFFDC2626), Color(0xFFF97316), Color(0xFFE11D48)],
          child: AidMateRefreshIndicator(
            color: AppColors.emergency,
            onRefresh: () async {
              ref.invalidate(firstAidGuidesProvider);
              try {
                await ref.read(firstAidGuidesProvider.future);
              } catch (_) {}
            },
            child: ListView(
              physics: aidMateRefreshPhysics,
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
            _UrgentHelpCard(
              callLabel: l10n.t('callEmergency'),
              dialerNote: l10n.t('dialerNote'),
              onCallTap: () => _confirmCall(context),
            ).animate().fadeIn(duration: 280.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
            const SizedBox(height: 22),
            const SectionHeader(
              title: 'Quick symptom shortcuts',
              subtitle: 'Tap a symptom to open its demo guide immediately.',
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: quickSymptomShortcuts.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final shortcut = quickSymptomShortcuts[index];
                  final style = styleForEmergencyCategory(shortcut.category);
                  return _QuickSymptomPill(
                    shortcut: shortcut,
                    style: style,
                    onTap: () => context.push('/first-aid/${shortcut.guideId}'),
                  ).animate(delay: (index * 30).ms).fadeIn(duration: 240.ms).slideX(begin: 0.08, end: 0, curve: Curves.easeOutCubic);
                },
              ),
            ),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Emergency options', subtitle: 'Choose the action you need.'),
            const SizedBox(height: 12),
            _ActionTile(
              icon: Icons.call_rounded,
              color: AppColors.emergency,
              title: l10n.t('callEmergency'),
              subtitle: 'Opens your phone dialer with 112. You place the call.',
              onTap: () => _confirmCall(context),
            ).animate(delay: 60.ms).fadeIn(duration: 260.ms).slideX(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
            const SizedBox(height: 12),
            _ActionTile(
              icon: Icons.airport_shuttle_rounded,
              color: const Color(0xFFBE123C),
              title: 'Call ambulance (108 / 102)',
              subtitle: 'Open dialer for emergency or maternal ambulance.',
              onTap: () => showCallAmbulanceSheet(context),
            ).animate(delay: 90.ms).fadeIn(duration: 260.ms).slideX(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
            const SizedBox(height: 12),
            _ActionTile(
              icon: Icons.local_taxi_rounded,
              color: const Color(0xFFD97706),
              title: 'Book Uber / Rapido',
              subtitle: 'For non-critical hospital visits only. Call 108/112 if urgent.',
              onTap: () => showBookRideSheet(context, ref),
            ).animate(delay: 120.ms).fadeIn(duration: 260.ms).slideX(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
            const SizedBox(height: 12),
            _ActionTile(
              icon: Icons.medical_services_outlined,
              color: AppColors.primary,
              title: 'First-aid guides',
              subtitle: 'Browse all ${guides.isEmpty ? 24 : guides.length} demo emergency topics.',
              onTap: () => context.go(Routes.firstAid),
            ).animate(delay: 110.ms).fadeIn(duration: 260.ms).slideX(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
            const SizedBox(height: 12),
            _ActionTile(
              icon: Icons.local_hospital_outlined,
              color: const Color(0xFF2563EB),
              title: 'Find nearby hospital',
              subtitle: 'See sample hospital listings. Availability is not real-time.',
              onTap: () => context.push(Routes.hospitals),
            ).animate(delay: 160.ms).fadeIn(duration: 260.ms).slideX(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
            const SizedBox(height: 24),
            SectionHeader(
              title: 'Emergency situations by category',
              subtitle: 'Demo placeholders only — not medical instructions.',
              actionLabel: l10n.t('seeAll'),
              onAction: () => context.go(Routes.firstAid),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: emergencyCategoryStyles.length,
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 122 + (MediaQuery.textScalerOf(context).scale(1.0) * 56),
              ),
              itemBuilder: (context, index) {
                final info = emergencyCategoryStyles[index];
                final count = counts[info.category];
                return _EmergencyCategoryCard(
                  info: info,
                  count: count,
                  onTap: () {
                    final uri = Uri(path: Routes.firstAid, queryParameters: {'category': info.category});
                    context.go(uri.toString());
                  },
                ).animate(delay: (index * 40).ms).fadeIn(duration: 260.ms).slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic);
              },
            ),
            const SizedBox(height: 20),
            const InfoBanner(message: 'AidMate does not contact ambulances, hospitals, or emergency contacts automatically.'),
            const SizedBox(height: 12),
            const InfoBanner(message: 'Demo content only. For real emergencies, use official emergency services.', icon: Icons.warning_amber_rounded, color: Color(0xFF9A5A00), background: Color(0xFFFFF8EF)),
          ],
        ),
        ),
      ),
    ),
    );
  }

  void _confirmCall(BuildContext context) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n.t('openDialer'), style: Theme.of(sheetContext).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('This will open your phone dialer with ${AppConstants.emergencyNumberDisplay}. AidMate cannot confirm the call was placed.', style: Theme.of(sheetContext).textTheme.bodyMedium),
          const SizedBox(height: 16),
          EmergencySosButton(label: l10n.t('callNow'), onPressed: () async { Navigator.pop(sheetContext); await _openDialer(context); }),
          const SizedBox(height: 10),
          AidMateSecondaryButton(label: l10n.t('cancel'), icon: Icons.close_rounded, onPressed: () => Navigator.pop(sheetContext)),
        ]),
      ),
    );
  }
}

class _UrgentHelpCard extends StatefulWidget {
  const _UrgentHelpCard({
    required this.callLabel,
    required this.dialerNote,
    required this.onCallTap,
  });

  final String callLabel;
  final String dialerNote;
  final VoidCallback onCallTap;

  @override
  State<_UrgentHelpCard> createState() => _UrgentHelpCardState();
}

class _UrgentHelpCardState extends State<_UrgentHelpCard> {
  bool _expanded = true;

  void _toggle() {
    HapticFeedback.selectionClick();
    setState(() => _expanded = !_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final badgeBg = isDark ? const Color(0xFF4C1D22) : const Color(0xFFFFE4E6);
    final badgeFg = isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF35191B), Color(0xFF231618)]
              : const [Color(0xFFFFF1F2), Color(0xFFFFF8F8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: isDark ? const Color(0xFF6B2A30) : const Color(0xFFFECDD3),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? AppColors.darkShadow : const Color(0x18D92D20),
            blurRadius: _expanded ? 16 : 10,
            offset: Offset(0, _expanded ? 6 : 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg - 1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              button: true,
              expanded: _expanded,
              label: 'Need urgent help? Tap to ${_expanded ? 'collapse' : 'expand'}',
              child: InkWell(
                onTap: _toggle,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                child: Padding(
                  padding: EdgeInsets.all(_expanded ? AppSpacing.lg : AppSpacing.md),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        width: _expanded ? 50 : 44,
                        height: _expanded ? 50 : 44,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFEF4444), Color(0xFFB91C1C)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(_expanded ? 16 : 14),
                          boxShadow: const [
                            BoxShadow(color: Color(0x33D92D20), blurRadius: 10, offset: Offset(0, 4)),
                          ],
                        ),
                        child: Icon(
                          Icons.emergency_rounded,
                          color: Colors.white,
                          size: _expanded ? 26 : 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'URGENT • INDIA 112',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: badgeFg,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 10,
                                      letterSpacing: 0.6,
                                    ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('Need urgent help?', style: Theme.of(context).textTheme.titleLarge),
                            if (!_expanded) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Tap to expand urgent call options',
                                style: Theme.of(context).textTheme.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (!_expanded)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Material(
                            color: AppColors.emergency,
                            borderRadius: BorderRadius.circular(999),
                            child: InkWell(
                              onTap: widget.onCallTap,
                              borderRadius: BorderRadius.circular(999),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.call_rounded, color: Colors.white, size: 15),
                                    SizedBox(width: 4),
                                    Text(
                                      '112',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: badgeBg,
                          shape: BoxShape.circle,
                        ),
                        child: AnimatedRotation(
                          turns: _expanded ? 0.5 : 0.0,
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: badgeFg,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 280),
              sizeCurve: Curves.easeOutCubic,
              firstCurve: Curves.easeOutCubic,
              secondCurve: Curves.easeInCubic,
              crossFadeState: _expanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
              firstChild: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'If someone is in danger or needs urgent medical care, contact emergency services now.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    EmergencySosButton(label: widget.callLabel, onPressed: widget.onCallTap),
                    const SizedBox(height: 10),
                    Text(widget.dialerNote, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              secondChild: const SizedBox(width: double.infinity, height: 0),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickSymptomPill extends StatelessWidget {
  const _QuickSymptomPill({
    required this.shortcut,
    required this.style,
    required this.onTap,
  });

  final QuickSymptomShortcut shortcut;
  final EmergencyCategoryStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? Color.lerp(style.color, Colors.white, 0.3)! : style.color;
    final bg = isDark ? Color.alphaBlend(style.color.withValues(alpha: 0.16), AppColors.darkSurface) : Colors.white;
    final border = isDark ? style.color.withValues(alpha: 0.38) : style.border;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        splashColor: style.color.withValues(alpha: 0.15),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: border),
            boxShadow: [
              BoxShadow(
                color: isDark ? AppColors.darkShadow : style.color.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: style.color.withValues(alpha: isDark ? 0.24 : 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(shortcut.icon, size: 15, color: fg),
              ),
              const SizedBox(width: 8),
              Text(
                shortcut.label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              if (shortcut.isUrgent) ...[
                const SizedBox(width: 6),
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.emergency,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.color, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        splashColor: color.withValues(alpha: 0.12),
        child: Ink(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
            boxShadow: [
              BoxShadow(
                color: isDark ? AppColors.darkShadow : const Color(0x0D0B2E20),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.22 : 0.11),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withValues(alpha: isDark ? 0.3 : 0.16)),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ])),
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceMuted : AppColors.mintSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.chevron_right_rounded, size: 18, color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
            ),
          ]),
        ),
      ),
    );
  }
}

class _EmergencyCategoryCard extends StatefulWidget {
  const _EmergencyCategoryCard({required this.info, required this.count, required this.onTap});
  final EmergencyCategoryStyle info;
  final int? count;
  final VoidCallback onTap;

  @override
  State<_EmergencyCategoryCard> createState() => _EmergencyCategoryCardState();
}

class _EmergencyCategoryCardState extends State<_EmergencyCategoryCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    final count = widget.count;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgTop = isDark
        ? Color.alphaBlend(info.color.withValues(alpha: 0.22), AppColors.darkSurface)
        : info.lightBg;
    final bgBottom = isDark
        ? Color.alphaBlend(info.color.withValues(alpha: 0.06), AppColors.darkSurface)
        : Colors.white;
    final border = isDark ? info.color.withValues(alpha: 0.36) : info.border;
    final accentFg = isDark ? Color.lerp(info.color, Colors.white, 0.3)! : info.color;
    final pillBg = isDark
        ? AppColors.darkSurface.withValues(alpha: 0.85)
        : Colors.white.withValues(alpha: 0.92);

    return AnimatedScale(
      scale: _pressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            widget.onTap();
          },
          onHighlightChanged: (v) => setState(() => _pressed = v),
          borderRadius: BorderRadius.circular(22),
          splashColor: info.color.withValues(alpha: isDark ? 0.24 : 0.14),
          highlightColor: info.color.withValues(alpha: isDark ? 0.12 : 0.06),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [bgTop, bgBottom],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: border),
              boxShadow: [
                BoxShadow(
                  color: isDark ? AppColors.darkShadow : info.color.withValues(alpha: 0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
                if (!isDark)
                  const BoxShadow(
                    color: Color(0x080B2E20),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(21),
              child: Stack(
                children: [
                  // Soft decorative ambient orb in top-right corner
                  Positioned(
                    top: -22,
                    right: -22,
                    child: Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: info.color.withValues(alpha: isDark ? 0.16 : 0.09),
                      ),
                    ),
                  ),
                  // Crisp tinted top accent strip
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 3.5,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            info.color.withValues(alpha: isDark ? 0.9 : 0.78),
                            accentFg.withValues(alpha: 0.28),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Card content
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 15, 14, 13),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2.5),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkSurface.withValues(alpha: 0.9)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: info.color.withValues(alpha: isDark ? 0.28 : 0.16),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: CategoryArtwork(
                                category: info.category,
                                fallbackIcon: info.icon,
                                fallbackColor: accentFg,
                                fallbackBg: info.color.withValues(alpha: isDark ? 0.22 : 0.14),
                                size: 52,
                                borderRadius: 15,
                              ),
                            ),
                            const Spacer(),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (count != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: pillBg,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(color: border),
                                    ),
                                    child: Text(
                                      '$count',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: accentFg,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 11,
                                          ),
                                    ),
                                  ),
                                const SizedBox(height: 8),
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: info.color.withValues(alpha: isDark ? 0.24 : 0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 13,
                                    color: accentFg,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          info.category,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.15,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          info.subtitle,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.textSecondary,
                                height: 1.25,
                              ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
