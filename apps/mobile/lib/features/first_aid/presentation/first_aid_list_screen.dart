import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_scroll_effects.dart';
import '../../../core/widgets/app_cards.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/widgets/category_artwork.dart';
import '../../../shared/providers/app_providers.dart';
import '../domain/first_aid_guide.dart';
import 'emergency_category_style.dart';

class FirstAidListScreen extends ConsumerStatefulWidget {
  const FirstAidListScreen({super.key, this.initialCategory});
  final String? initialCategory;

  @override
  ConsumerState<FirstAidListScreen> createState() => _FirstAidListScreenState();
}

class _FirstAidListScreenState extends ConsumerState<FirstAidListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  late String _category;

  @override
  void initState() {
    super.initState();
    _category = (widget.initialCategory != null && widget.initialCategory!.isNotEmpty)
        ? widget.initialCategory!
        : 'All';
  }

  @override
  void didUpdateWidget(covariant FirstAidListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategory != oldWidget.initialCategory) {
      _category = (widget.initialCategory != null && widget.initialCategory!.isNotEmpty)
          ? widget.initialCategory!
          : 'All';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final guidesAsync = ref.watch(firstAidGuidesProvider);
    final selectedStyle = _category == 'All' ? null : styleForEmergencyCategory(_category);
    final accentColors = selectedStyle != null
        ? [
            selectedStyle.color,
            Color.lerp(selectedStyle.color, AppColors.primary, 0.45)!,
            selectedStyle.color,
          ]
        : const [Color(0xFF059669), Color(0xFF1F8F5F), Color(0xFF0F766E)];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l10n.t('firstAidLibrary'))),
      body: SafeArea(
        child: guidesAsync.when(
          loading: () => ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: const [
              LoadingSkeleton(),
              SizedBox(height: 12),
              LoadingSkeleton(),
              SizedBox(height: 12),
              LoadingSkeleton(),
            ],
          ),
          error: (e, _) => ErrorStateCard(
            message: e.toString(),
            onRetry: () => ref.invalidate(firstAidGuidesProvider),
            retryLabel: l10n.t('retry'),
          ),
          data: (guides) {
            final counts = <String, int>{};
            for (final g in guides) {
              counts[g.category] = (counts[g.category] ?? 0) + 1;
            }
            final categories = ['All', ...counts.keys];
            final filtered = guides.where((g) {
              final q = _query.trim().toLowerCase();
              final matchesQuery = q.isEmpty ||
                  g.title.toLowerCase().contains(q) ||
                  g.summary.toLowerCase().contains(q) ||
                  g.category.toLowerCase().contains(q);
              final matchesCategory = _category == 'All' || g.category == _category;
              return matchesQuery && matchesCategory;
            }).toList();
            final urgentCount = filtered.where((g) => isCriticalEmergencyTopic(g.id)).length;

            return AnimatedScrollEffects(
              accentColors: accentColors,
              child: AidMateRefreshIndicator(
                color: selectedStyle?.color,
                onRefresh: () async {
                  ref.invalidate(firstAidGuidesProvider);
                  await ref.read(firstAidGuidesProvider.future).catchError((_) => const <FirstAidGuide>[]);
                },
                child: ListView(
                  physics: aidMateRefreshPhysics,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                  const InfoBanner(
                    message: 'Demo content — not medical instructions. For real emergencies, contact emergency services.',
                    icon: Icons.science_outlined,
                    color: Color(0xFF9A5A00),
                    background: Color(0xFFFFF8EF),
                  ),
                  const SizedBox(height: 14),
                  if (selectedStyle != null) ...[
                    _CategoryHeroBanner(
                      style: selectedStyle,
                      count: counts[selectedStyle.category] ?? 0,
                      onShowAll: () => setState(() => _category = 'All'),
                    ).animate(key: ValueKey('hero-${selectedStyle.category}')).fadeIn(duration: 240.ms).slideY(begin: -0.04, end: 0, curve: Curves.easeOutCubic),
                    const SizedBox(height: 14),
                  ],
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: l10n.t('searchHelp'),
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: _clearSearch,
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded, size: 20),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final c = categories[i];
                        final count = c == 'All' ? guides.length : (counts[c] ?? 0);
                        final selected = c == _category;
                        final chipColor = c == 'All' ? AppColors.primary : styleForEmergencyCategory(c).color;
                        final adaptedChipFg = isDark ? Color.lerp(chipColor, Colors.white, 0.3)! : chipColor;
                        return ChoiceChip(
                          label: Text('$c ($count)'),
                          selected: selected,
                          selectedColor: chipColor.withValues(alpha: isDark ? 0.28 : 0.16),
                          checkmarkColor: adaptedChipFg,
                          side: BorderSide(
                            color: selected
                                ? chipColor.withValues(alpha: isDark ? 0.65 : 0.5)
                                : (isDark ? AppColors.darkBorder : AppColors.border),
                          ),
                          labelStyle: TextStyle(
                            color: selected
                                ? adaptedChipFg
                                : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                          ),
                          onSelected: (_) => setState(() => _category = c),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Showing ${filtered.length} of ${guides.length} demo situations',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (urgentCount > 0)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(color: AppColors.emergency, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '$urgentCount high priority',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: isDark ? AppColors.darkEmergency : AppColors.emergency,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (filtered.isEmpty)
                    const EmptyState(
                      title: 'No guides found',
                      message: 'Try a different search or category.',
                      icon: Icons.search_off_rounded,
                    )
                  else
                    ...filtered.asMap().entries.map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _GuideCard(
                              guide: entry.value,
                              onTap: () => context.push('/first-aid/${entry.value.id}'),
                            ).animate(delay: (entry.key * 35).ms).fadeIn(duration: 260.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
                          ),
                        ),
                ],
              ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CategoryHeroBanner extends StatelessWidget {
  const _CategoryHeroBanner({
    required this.style,
    required this.count,
    required this.onShowAll,
  });

  final EmergencyCategoryStyle style;
  final int count;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgTop = isDark ? Color.alphaBlend(style.color.withValues(alpha: 0.2), AppColors.darkSurface) : style.lightBg;
    final bgBottom = isDark ? AppColors.darkSurface : Colors.white;
    final border = isDark ? style.color.withValues(alpha: 0.4) : style.border;
    final fg = isDark ? Color.lerp(style.color, Colors.white, 0.3)! : style.color;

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
        boxShadow: [
          BoxShadow(
            color: isDark ? AppColors.darkShadow : style.color.withValues(alpha: 0.09),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CategoryArtwork(
            category: style.category,
            fallbackIcon: style.icon,
            fallbackColor: fg,
            fallbackBg: style.color.withValues(alpha: isDark ? 0.24 : 0.14),
            size: 56,
            borderRadius: 16,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(style.category, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(style.subtitle, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: style.color.withValues(alpha: isDark ? 0.24 : 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$count demo ${count == 1 ? 'topic' : 'topics'}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: fg,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                      ),
                    ),
                    InkWell(
                      onTap: onShowAll,
                      borderRadius: BorderRadius.circular(999),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        child: Text(
                          'Show all',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: isDark ? AppColors.darkPrimary : AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.guide, required this.onTap});
  final FirstAidGuide guide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = styleForEmergencyCategory(guide.category);
    final isUrgent = isCriticalEmergencyTopic(guide.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final adaptedColor = isDark ? Color.lerp(style.color, Colors.white, 0.28)! : style.color;
    final surfaceStart = isDark
        ? Color.alphaBlend(style.color.withValues(alpha: 0.08), AppColors.darkSurface)
        : Color.lerp(Colors.white, style.lightBg, 0.55)!;
    final surfaceEnd = isDark ? AppColors.darkSurface : Colors.white;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        splashColor: style.color.withValues(alpha: isDark ? 0.22 : 0.12),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [surfaceStart, surfaceEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(
              color: isDark ? style.color.withValues(alpha: 0.34) : style.border,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark ? AppColors.darkShadow : style.color.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg - 1),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 4.5, color: isUrgent ? AppColors.emergency : style.color),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CategoryArtwork(
                            category: guide.category,
                            fallbackIcon: style.icon,
                            fallbackColor: adaptedColor,
                            fallbackBg: isDark ? style.color.withValues(alpha: 0.2) : style.lightBg,
                            size: 56,
                            borderRadius: 16,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(guide.title, style: Theme.of(context).textTheme.titleSmall),
                                    ),
                                    const SizedBox(width: 6),
                                    const DemoPill(label: 'Demo'),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(guide.summary, style: Theme.of(context).textTheme.bodyMedium),
                                const SizedBox(height: 9),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    if (isUrgent)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: isDark ? AppColors.darkEmergencySoft : AppColors.emergencySoft,
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 6,
                                              height: 6,
                                              decoration: const BoxDecoration(
                                                color: AppColors.emergency,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Urgent',
                                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                    color: isDark ? AppColors.darkEmergency : AppColors.emergency,
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 11,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    Text(
                                      guide.category,
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: adaptedColor,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    Text(
                                      '• ${guide.steps.length} steps',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Icon(
                              Icons.chevron_right_rounded,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                            ),
                          ),
                        ],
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
  }
}
