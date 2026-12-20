import 'dart:async';
import 'dart:math' as math;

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
import '../../../core/utils/location_permission_service.dart';
import '../../../core/widgets/animated_scroll_effects.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_cards.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/widgets/category_artwork.dart';
import '../../../core/widgets/transport_sheets.dart';
import '../../../shared/providers/app_providers.dart';
import '../../first_aid/presentation/emergency_category_style.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(authControllerProvider).asData?.value;
    final guidesAsync = ref.watch(firstAidGuidesProvider);
    final name = user?.name.split(' ').first ?? l10n.t('guest');
    final savedLocation = ref.watch(userLocationProvider);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final topInset = MediaQuery.paddingOf(context).top;
    final categoryGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 220,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      mainAxisExtent: 122 + (56 * textScale),
    );

    final double headerHeight = 124.0 + (textScale > 1.0 ? (textScale - 1.0) * 44.0 : 0.0);
    final double searchHeight = 46.0 + (textScale > 1.0 ? (textScale - 1.0) * 16.0 : 0.0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerTopColor = isDark ? const Color(0xFF0D5B3E) : const Color(0xFF42CF88);
    final headerBottomColor = isDark ? const Color(0xFF114431) : const Color(0xFF83E4B3);
    final headerTextColor = isDark ? AppColors.darkTextPrimary : const Color(0xFF062819);
    final headerSubColor = isDark ? const Color(0xFFB4E8CD) : const Color(0xFF0A3D26);
    final actionSurface = isDark ? AppColors.darkSurface : Colors.white;
    final actionBorder = isDark ? AppColors.darkBorder : const Color(0xFF6DD49F);
    final primaryText = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryText = isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          if (topInset > 0)
            AnimatedContainer(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeInOutCubic,
              height: topInset,
              color: headerTopColor,
            ),
          Expanded(
            child: AnimatedScrollEffects(
              accentColors: const [Color(0xFF0E5C3B), Color(0xFF1F8F5F), Color(0xFF2563EB)],
              child: AidMateRefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(firstAidGuidesProvider);
                  ref.invalidate(hospitalsProvider);
                  ref.invalidate(labsProvider);
                  try {
                    await Future.wait([
                      ref.read(firstAidGuidesProvider.future),
                      ref.read(hospitalsProvider.future),
                      ref.read(labsProvider.future),
                    ]);
                  } catch (_) {}
                },
                child: CustomScrollView(
                  physics: aidMateRefreshPhysics,
                  slivers: [
                SliverToBoxAdapter(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeInOutCubic,
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xs),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [headerTopColor, headerBottomColor],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const AppLogo(size: 18),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'AIDMATE CARE',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: headerSubColor,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.8,
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Hello, $name',
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                      height: 1.15,
                                      color: headerTextColor,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              InkWell(
                                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                onTap: () => _showLocationSheet(context, ref),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        savedLocation?.isGps == true
                                            ? Icons.my_location_rounded
                                            : Icons.location_on_rounded,
                                        color: headerSubColor,
                                        size: 17,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          savedLocation?.hasAnyLocation == true
                                              ? (savedLocation!.label ?? l10n.t('locationPrompt'))
                                              : l10n.t('locationPrompt'),
                                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                color: headerTextColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Icon(Icons.keyboard_arrow_down_rounded, color: headerTextColor, size: 20),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const _FloatingHeartButton(),
                              const SizedBox(width: 8),
                              Material(
                                color: actionSurface,
                                shape: CircleBorder(side: BorderSide(color: actionBorder)),
                                elevation: 0,
                                child: IconButton(
                                  onPressed: () => ref.read(themeModeProvider.notifier).toggleLightDark(Theme.of(context).brightness),
                                  icon: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 280),
                                    switchInCurve: Curves.easeOutBack,
                                    switchOutCurve: Curves.easeIn,
                                    transitionBuilder: (child, animation) {
                                      return RotationTransition(
                                        turns: Tween<double>(begin: 0.75, end: 1.0).animate(animation),
                                        child: ScaleTransition(
                                          scale: animation,
                                          child: FadeTransition(opacity: animation, child: child),
                                        ),
                                      );
                                    },
                                    child: Icon(
                                      isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                                      key: ValueKey(isDark),
                                      color: isDark ? const Color(0xFFFBBF24) : primaryText,
                                    ),
                                  ),
                                  tooltip: isDark ? l10n.t('lightMode') : l10n.t('darkMode'),
                                  constraints: const BoxConstraints.tightFor(width: 48, height: 48),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverAppBar(
                  primary: false,
                  automaticallyImplyLeading: false,
                  toolbarHeight: 0,
                  floating: true,
                  snap: true,
                  pinned: false,
                  elevation: 0,
                  scrolledUnderElevation: 4,
                  shadowColor: isDark ? AppColors.darkShadow : const Color(0x181A2E26),
                  backgroundColor: headerBottomColor,
                  surfaceTintColor: Colors.transparent,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                  ),
                  bottom: PreferredSize(
                    preferredSize: Size.fromHeight(headerHeight),
                    child: _HomeSearchAndTabsHeader(
                      hints: [
                        l10n.t('searchHelp'),
                        'Search "bleeding" or "burns"...',
                        'Search "choking" or "breathing"...',
                        'Search "chest pain" or "stroke"...',
                        'Search "snake bite" or "heat"...',
                        'Search "nearby hospitals"...',
                        'Search "blood test" or "diagnostic lab"...',
                      ],
                      height: headerHeight,
                      searchHeight: searchHeight,
                      onSearchTap: () => context.go(Routes.firstAid),
                      tabs: [
                        _HeaderNavOption(
                          icon: Icons.local_hospital_rounded,
                          label: 'Hospitals',
                          accent: isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
                          onTap: () => context.push(Routes.hospitals),
                        ),
                        _HeaderNavOption(
                          icon: Icons.biotech_rounded,
                          label: 'Labs',
                          accent: isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0F766E),
                          onTap: () => context.push(Routes.labs),
                        ),
                        _HeaderNavOption(
                          icon: Icons.healing_rounded,
                          label: 'Injury',
                          accent: isDark ? const Color(0xFFFB7185) : const Color(0xFFE11D48),
                          onTap: () => context.go(Uri(path: Routes.firstAid, queryParameters: const {'category': 'Injury'}).toString()),
                        ),
                        _HeaderNavOption(
                          icon: Icons.air_rounded,
                          label: 'Breathing',
                          accent: isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
                          onTap: () => context.go(Uri(path: Routes.firstAid, queryParameters: const {'category': 'Breathing'}).toString()),
                        ),
                        _HeaderNavOption(
                          icon: Icons.monitor_heart_outlined,
                          label: 'Heart & Neuro',
                          accent: isDark ? const Color(0xFFFDA4AF) : const Color(0xFFBE123C),
                          onTap: () => context.go(Uri(path: Routes.firstAid, queryParameters: const {'category': 'Heart & Neuro'}).toString()),
                        ),
                        _HeaderNavOption(
                          icon: Icons.wb_sunny_outlined,
                          label: 'Environment',
                          accent: isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
                          onTap: () => context.go(Uri(path: Routes.firstAid, queryParameters: const {'category': 'Environment'}).toString()),
                        ),
                        _HeaderNavOption(
                          icon: Icons.pest_control_outlined,
                          label: 'Bite/Sting',
                          accent: isDark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED),
                          onTap: () => context.go(Uri(path: Routes.firstAid, queryParameters: const {'category': 'Bite/Sting'}).toString()),
                        ),
                        _HeaderNavOption(
                          icon: Icons.science_outlined,
                          label: 'Poisoning',
                          accent: isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0F766E),
                          onTap: () => context.go(Uri(path: Routes.firstAid, queryParameters: const {'category': 'Poisoning'}).toString()),
                        ),
                        _HeaderNavOption(
                          icon: Icons.child_care_rounded,
                          label: 'Maternal & Child',
                          accent: isDark ? const Color(0xFFF472B6) : const Color(0xFFDB2777),
                          onTap: () => context.go(Uri(path: Routes.firstAid, queryParameters: const {'category': 'Maternal & Child'}).toString()),
                        ),
                        _HeaderNavOption(
                          icon: Icons.settings_rounded,
                          label: l10n.t('settings'),
                          accent: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                          onTap: () => context.push(Routes.settings),
                        ),
                      ],
                    ),
                  ),
                ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      boxShadow: const [BoxShadow(color: Color(0x30D92D20), blurRadius: 20, offset: Offset(0, 8))],
                    ),
                    child: EmergencySosButton(label: l10n.t('sos'), onPressed: () => context.go(Routes.emergency)),
                  )
                      .animate()
                      .fadeIn(duration: 280.ms)
                      .scale(begin: const Offset(0.97, 0.97), end: const Offset(1, 1), curve: Curves.easeOutCubic),
                  const SizedBox(height: 8),
                  Text(
                    l10n.t('contactEmergency'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: secondaryText),
                  ),
                ],
              ),
            ),
          ),
            SliverToBoxAdapter(
              child: _FeaturedCareCarousel(
                onAssistantTap: () => context.go(Routes.assistant),
                onHospitalTap: () => context.push(Routes.hospitals),
                onLabTap: () => context.push(Routes.labs),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                child: SectionHeader(title: l10n.t('quickActions'), subtitle: 'One-tap actions you need in a hurry.'),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 148 + (textScale > 1.0 ? (textScale - 1.0) * 44 : 0),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 14),
                  children: [
                    _QuickAction(
                      icon: Icons.call_rounded,
                      label: 'Call 112',
                      subtitle: 'Open dialer',
                      badge: 'SOS',
                      color: AppColors.emergencySoft,
                      iconColor: AppColors.emergency,
                      borderColor: const Color(0xFFFECDD3),
                      index: 0,
                      onTap: () => _confirmCallNumber(context, number: AppConstants.emergencyNumber, label: 'Emergency 112 (India)'),
                    ),
                    _QuickAction(
                      icon: Icons.airport_shuttle_rounded,
                      label: 'Ambulance',
                      subtitle: '108 / 102 India',
                      badge: '108',
                      color: const Color(0xFFFFF1F2),
                      iconColor: const Color(0xFFBE123C),
                      borderColor: const Color(0xFFFDA4AF),
                      index: 1,
                      onTap: () => showCallAmbulanceSheet(context),
                    ),
                    _QuickAction(
                      icon: Icons.local_taxi_rounded,
                      label: 'Uber / Rapido',
                      subtitle: 'Ride to hospital',
                      badge: 'Ride',
                      color: const Color(0xFFFFFBEB),
                      iconColor: const Color(0xFFB45309),
                      borderColor: const Color(0xFFFDE68A),
                      index: 2,
                      onTap: () => showBookRideSheet(context, ref),
                    ),
                    _QuickAction(
                      icon: Icons.phone_in_talk_rounded,
                      label: 'Helplines',
                      subtitle: 'India numbers',
                      badge: '6',
                      color: const Color(0xFFFFF7ED),
                      iconColor: const Color(0xFFEA580C),
                      borderColor: const Color(0xFFFED7AA),
                      index: 3,
                      onTap: () => _showHelplinesSheet(context),
                    ),
                    _QuickAction(
                      icon: Icons.my_location_rounded,
                      label: 'Copy location',
                      subtitle: 'Share GPS link',
                      badge: 'GPS',
                      color: const Color(0xFFECFEFF),
                      iconColor: const Color(0xFF0891B2),
                      borderColor: const Color(0xFFA5F3FC),
                      index: 4,
                      onTap: () => _copyLocation(context, ref),
                    ),
                    _QuickAction(
                      icon: Icons.medical_services_rounded,
                      label: 'First aid',
                      subtitle: 'Demo guides',
                      badge: '24',
                      color: AppColors.primarySoft,
                      iconColor: AppColors.primary,
                      borderColor: const Color(0xFFBCE3CF),
                      index: 5,
                      onTap: () => context.go(Routes.firstAid),
                    ),
                    _QuickAction(
                      icon: Icons.local_hospital_rounded,
                      label: 'Hospitals',
                      subtitle: 'Nearest care',
                      badge: 'Maps',
                      color: const Color(0xFFEFF6FF),
                      iconColor: const Color(0xFF2563EB),
                      borderColor: const Color(0xFFBFDBFE),
                      index: 6,
                      onTap: () => context.push(Routes.hospitals),
                    ),
                    _QuickAction(
                      icon: Icons.biotech_rounded,
                      label: 'Test labs',
                      subtitle: 'Diagnostic',
                      badge: 'Labs',
                      color: const Color(0xFFF0FDFA),
                      iconColor: const Color(0xFF0F766E),
                      borderColor: const Color(0xFF99F6E4),
                      index: 7,
                      onTap: () => context.push(Routes.labs),
                    ),
                    _QuickAction(
                      icon: Icons.local_pharmacy_rounded,
                      label: 'Order meds',
                      subtitle: '1mg, PharmEasy',
                      badge: 'Shop',
                      color: const Color(0xFFECFDF5),
                      iconColor: const Color(0xFF059669),
                      borderColor: const Color(0xFFA7F3D0),
                      index: 8,
                      onTap: () => showOrderMedicinesSheet(context, ref),
                    ),
                    _QuickAction(
                      icon: Icons.event_available_rounded,
                      label: 'Book doctor',
                      subtitle: 'Practo, Apollo',
                      badge: 'Care',
                      color: const Color(0xFFEEF2FF),
                      iconColor: const Color(0xFF4F46E5),
                      borderColor: const Color(0xFFC7D2FE),
                      index: 9,
                      onTap: () => showBookDoctorSheet(context, ref),
                    ),
                    _QuickAction(
                      icon: Icons.auto_awesome_rounded,
                      label: 'Ask assistant',
                      subtitle: 'Demo AI chat',
                      badge: 'AI',
                      color: const Color(0xFFF5F3FF),
                      iconColor: const Color(0xFF7C3AED),
                      borderColor: const Color(0xFFDDD6FE),
                      index: 10,
                      onTap: () => context.go(Routes.assistant),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                child: SectionHeader(
                  title: l10n.t('categories'),
                  subtitle: 'Browse demo guides grouped by emergency type.',
                  actionLabel: l10n.t('seeAll'),
                  onAction: () => context.go(Routes.firstAid),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
              sliver: guidesAsync.when(
                data: (guides) {
                  final counts = <String, int>{};
                  for (final g in guides) {
                    counts[g.category] = (counts[g.category] ?? 0) + 1;
                  }
                  return SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final style = emergencyCategoryStyles[index];
                        return _CategoryCard(
                          style: style,
                          count: counts[style.category],
                          index: index,
                          onTap: () {
                            final uri = Uri(
                              path: Routes.firstAid,
                              queryParameters: {'category': style.category},
                            );
                            context.go(uri.toString());
                          },
                        );
                      },
                      childCount: emergencyCategoryStyles.length,
                    ),
                    gridDelegate: categoryGridDelegate,
                  );
                },
                loading: () => SliverGrid(
                  delegate: SliverChildBuilderDelegate((context, index) => const LoadingSkeleton(height: 150), childCount: 4),
                  gridDelegate: categoryGridDelegate,
                ),
                error: (e, _) => SliverToBoxAdapter(child: ErrorStateCard(message: e.toString(), onRetry: () => ref.invalidate(firstAidGuidesProvider))),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                child: SectionHeader(title: l10n.t('nearbyHospitals'), subtitle: 'Sample listings for preview. Not real-time availability.', actionLabel: l10n.t('seeAll'), onAction: () => context.push(Routes.hospitals)),
              ),
            ),
            SliverToBoxAdapter(
              child: ref.watch(hospitalsProvider).when(
                data: (items) {
                  final previewItems = items.take(3).toList();
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < previewItems.length; i++) ...[
                            if (i > 0) const SizedBox(width: 12),
                            _HospitalPreviewCard(
                              name: previewItems[i].name,
                              address: previewItems[i].address,
                              status: previewItems[i].openStatus,
                              onTap: () => context.push(Routes.hospitals),
                            ).animate(delay: (i * 70).ms).fadeIn(duration: 300.ms).slideX(begin: 0.08, end: 0, curve: Curves.easeOutCubic),
                          ],
                        ],
                      ),
                    ),
                  );
                },
                loading: () => const SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                  child: Row(
                    children: [
                      SizedBox(width: 260, child: LoadingSkeleton(height: 170)),
                      SizedBox(width: 12),
                      SizedBox(width: 260, child: LoadingSkeleton(height: 170)),
                    ],
                  ),
                ),
                error: (e, _) => Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: Text(e.toString())),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                child: SectionHeader(
                  title: l10n.t('nearbyLabs'),
                  subtitle: 'Sample diagnostic labs. Open Maps for real nearby labs.',
                  actionLabel: l10n.t('seeAll'),
                  onAction: () => context.push(Routes.labs),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: ref.watch(labsProvider).when(
                data: (items) {
                  final previewItems = items.take(3).toList();
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < previewItems.length; i++) ...[
                            if (i > 0) const SizedBox(width: 12),
                            _LabPreviewCard(
                              name: previewItems[i].name,
                              address: previewItems[i].address,
                              tests: previewItems[i].tests,
                              homeCollection: previewItems[i].homeCollection,
                              onTap: () => context.push(Routes.labs),
                            ).animate(delay: (i * 70).ms).fadeIn(duration: 300.ms).slideX(begin: 0.08, end: 0, curve: Curves.easeOutCubic),
                          ],
                        ],
                      ),
                    ),
                  );
                },
                loading: () => const SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                  child: Row(
                    children: [
                      SizedBox(width: 260, child: LoadingSkeleton(height: 170)),
                      SizedBox(width: 12),
                      SizedBox(width: 260, child: LoadingSkeleton(height: 170)),
                    ],
                  ),
                ),
                error: (e, _) => Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: Text(e.toString())),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SectionHeader(title: l10n.t('safeInfo')),
                  const SizedBox(height: AppSpacing.md),
                  const InfoBanner(message: 'In a life-threatening emergency, call your local emergency number immediately. AidMate does not contact emergency services for you.'),
                  const SizedBox(height: 12),
                  const InfoBanner(message: 'Demo content in this app is for interface preview only and is not medical instruction.', icon: Icons.science_outlined, color: Color(0xFF9A5A00), background: Color(0xFFFFF8EF)),
                  const SizedBox(height: 24),
                ]).animate().fadeIn(delay: 120.ms, duration: 300.ms).slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic),
              ),
            ),
          ],
        ),
        ),
      ),
    ),
        ],
      ),
    );
  }

  Future<void> _openDialer(BuildContext context, String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    try {
      var ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        ok = await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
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

  void _confirmCallNumber(
    BuildContext context, {
    required String number,
    required String label,
  }) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.t('openDialer'), style: Theme.of(sheetContext).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'This will open your phone dialer with $label ($number). AidMate cannot confirm the call was placed.',
              style: Theme.of(sheetContext).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            EmergencySosButton(
              label: 'Call $number now',
              onPressed: () async {
                Navigator.pop(sheetContext);
                await _openDialer(context, number);
              },
            ),
            const SizedBox(height: 10),
            AidMateSecondaryButton(
              label: l10n.t('cancel'),
              icon: Icons.close_rounded,
              onPressed: () => Navigator.pop(sheetContext),
            ),
          ],
        ),
      ),
    );
  }

  void _showHelplinesSheet(BuildContext context) {
    const helplines = <(String number, String title, String subtitle, IconData icon, Color color)>[
      ('112', 'National Emergency', 'All-in-one India emergency', Icons.emergency_rounded, AppColors.emergency),
      ('108', 'Ambulance', 'Emergency medical response', Icons.local_hospital_rounded, Color(0xFF2563EB)),
      ('100', 'Police', 'Immediate safety & rescue', Icons.local_police_rounded, Color(0xFF1E3A8A)),
      ('101', 'Fire & Rescue', 'Fire or gas hazard response', Icons.local_fire_department_rounded, Color(0xFFEA580C)),
      ('1098', 'Childline', 'Urgent help for children', Icons.child_care_rounded, Color(0xFFDB2777)),
      ('181', 'Women Helpline', '24×7 support & safety', Icons.shield_rounded, Color(0xFF7C3AED)),
    ];

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('India Emergency Helplines', style: Theme.of(sheetContext).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Tap a number to open your phone dialer. You place the call.',
                style: Theme.of(sheetContext).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              ...helplines.map((h) {
                final (number, title, subtitle, icon, color) = h;
                final fg = isDark ? Color.lerp(color, Colors.white, 0.3)! : color;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: isDark ? AppColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _confirmCallNumber(context, number: number, label: title);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: color.withValues(alpha: isDark ? 0.36 : 0.24),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: isDark ? 0.22 : 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(icon, color: fg, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(title, style: Theme.of(sheetContext).textTheme.titleSmall),
                                  Text(subtitle, style: Theme.of(sheetContext).textTheme.bodySmall),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: isDark ? 0.22 : 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.call_rounded, size: 14, color: fg),
                                  const SizedBox(width: 4),
                                  Text(
                                    number,
                                    style: TextStyle(
                                      color: fg,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Future<void> _copyLocation(BuildContext context, WidgetRef ref) async {
    var loc = ref.read(userLocationProvider);
    if (loc == null || !loc.hasAnyLocation) {
      final result = await const LocationPermissionService().requestAndGetLocation();
      final pos = result.position;
      if (result.granted && pos != null) {
        loc = UserLocationState(
          latitude: pos.latitude,
          longitude: pos.longitude,
          label: 'Current GPS location',
          isGps: true,
        );
        ref.read(userLocationProvider.notifier).state = loc;
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${result.message} Enter your area manually instead.')),
          );
          _showLocationSheet(context, ref);
        }
        return;
      }
    }

    final text = loc.hasCoordinates
        ? 'Emergency location: ${loc.latitude!.toStringAsFixed(5)}, ${loc.longitude!.toStringAsFixed(5)}\nhttps://maps.google.com/?q=${loc.latitude!.toStringAsFixed(5)},${loc.longitude!.toStringAsFixed(5)}'
        : 'Emergency location: ${loc.label}';
    await Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.selectionClick();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location details copied to clipboard.')),
      );
    }
  }

  void _showLocationSheet(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = ref.read(userLocationProvider);
    final controller = TextEditingController(
      text: (current != null && !current.isGps) ? (current.label ?? '') : '',
    );
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.xl,
        ),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n.t('locationPrompt'), style: Theme.of(sheetContext).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('AidMate does not guess your location. Location is used only when you ask for nearby help.', style: Theme.of(sheetContext).textTheme.bodyMedium),
          const SizedBox(height: 16),
          AidMatePrimaryButton(
            label: l10n.t('useMyLocation'),
            icon: Icons.my_location_rounded,
            onPressed: () async {
              Navigator.pop(sheetContext);
              final result = await const LocationPermissionService().requestAndGetLocation();
              if (!context.mounted) return;
              final pos = result.position;
              if (result.granted && pos != null) {
                ref.read(userLocationProvider.notifier).state = UserLocationState(
                  latitude: pos.latitude,
                  longitude: pos.longitude,
                  label: 'Current GPS location',
                  isGps: true,
                );
              }
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.message)));
            },
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: l10n.t('manualLocation'),
              prefixIcon: const Icon(Icons.edit_location_alt_outlined),
            ),
          ),
          const SizedBox(height: 12),
          AidMateSecondaryButton(
            label: l10n.t('save'),
            icon: Icons.check_rounded,
            onPressed: () {
              final text = controller.text.trim();
              Navigator.pop(sheetContext);
              if (text.isNotEmpty) {
                ref.read(userLocationProvider.notifier).state = UserLocationState(
                  label: text,
                  isGps: false,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Location set to "$text".')),
                );
              }
            },
          ),
        ]),
      ),
    ).whenComplete(controller.dispose);
  }
}

class _FeaturedCardData {
  const _FeaturedCardData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradientColors,
    required this.shadowColor,
    required this.dotColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;
  final Color shadowColor;
  final Color dotColor;
  final VoidCallback onTap;
}

class _FeaturedCareCarousel extends StatefulWidget {
  const _FeaturedCareCarousel({
    required this.onAssistantTap,
    required this.onHospitalTap,
    required this.onLabTap,
  });

  final VoidCallback onAssistantTap;
  final VoidCallback onHospitalTap;
  final VoidCallback onLabTap;

  @override
  State<_FeaturedCareCarousel> createState() => _FeaturedCareCarouselState();
}

class _FeaturedCareCarouselState extends State<_FeaturedCareCarousel> {
  final _controller = PageController(viewportFraction: 0.88);
  int _activeIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final carouselHeight = 58.0 + (68.0 * textScale);

    final cards = [
      _FeaturedCardData(
        title: 'Ask AidMate assistant',
        subtitle: 'Get guided help with clear next steps. Demo responses only.',
        icon: Icons.support_agent_rounded,
        gradientColors: const [Color(0xFF0F766E), Color(0xFF1F8F5F), Color(0xFF2FA877)],
        shadowColor: const Color(0x28166B47),
        dotColor: const Color(0xFF1F8F5F),
        onTap: widget.onAssistantTap,
      ),
      _FeaturedCardData(
        title: 'Nearest hospital',
        subtitle: 'Use GPS or enter your area to find real hospitals in Maps.',
        icon: Icons.local_hospital_rounded,
        gradientColors: const [Color(0xFF1E40AF), Color(0xFF2563EB), Color(0xFF3B82F6)],
        shadowColor: const Color(0x2A1D4ED8),
        dotColor: const Color(0xFF2563EB),
        onTap: widget.onHospitalTap,
      ),
      _FeaturedCardData(
        title: 'Diagnostic test labs',
        subtitle: 'Find blood test, X-Ray, ECG & pathology labs near you.',
        icon: Icons.biotech_rounded,
        gradientColors: const [Color(0xFF5B21B6), Color(0xFF7C3AED), Color(0xFF9333EA)],
        shadowColor: const Color(0x2A6D28D9),
        dotColor: const Color(0xFF7C3AED),
        onTap: widget.onLabTap,
      ),
    ];

    return Column(
      children: [
        SizedBox(
          height: carouselHeight,
          child: PageView.builder(
            controller: _controller,
            padEnds: false,
            itemCount: cards.length,
            onPageChanged: (index) => setState(() => _activeIndex = index),
            itemBuilder: (context, index) {
              final data = cards[index];
              final leftPad = index == 0 ? AppSpacing.lg : 6.0;
              final rightPad = index == cards.length - 1 ? AppSpacing.lg : 6.0;
              return AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  var page = _activeIndex.toDouble();
                  if (_controller.hasClients && _controller.position.haveDimensions) {
                    page = _controller.page ?? _activeIndex.toDouble();
                  }
                  final dist = (page - index).abs().clamp(0.0, 1.0);
                  final scale = 1.0 - (dist * 0.055);
                  final opacity = 1.0 - (dist * 0.16);
                  return Transform.scale(
                    scale: scale,
                    alignment: Alignment.center,
                    child: Opacity(opacity: opacity, child: child),
                  );
                },
                child: Padding(
                  padding: EdgeInsets.fromLTRB(leftPad, 0, rightPad, 6),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      boxShadow: [
                        BoxShadow(
                          color: data.shadowColor,
                          blurRadius: 16,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      child: InkWell(
                        onTap: data.onTap,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                        splashColor: Colors.white.withValues(alpha: 0.2),
                        child: Ink(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: data.gradientColors,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(data.icon, color: Colors.white, size: 28),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data.title,
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      data.subtitle,
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                            color: Colors.white.withValues(alpha: 0.92),
                                          ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        )
            .animate()
            .fadeIn(delay: 80.ms, duration: 360.ms)
            .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic)
            .shimmer(delay: 480.ms, duration: 950.ms, color: Colors.white.withValues(alpha: 0.2)),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(cards.length, (i) {
            final active = i == _activeIndex;
            return GestureDetector(
              onTap: () => _controller.animateToPage(
                i,
                duration: const Duration(milliseconds: 340),
                curve: Curves.easeOutCubic,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: active ? 24 : 8,
                height: 7,
                decoration: BoxDecoration(
                  color: active
                      ? cards[i].dotColor
                      : (Theme.of(context).brightness == Brightness.dark
                          ? Colors.white.withValues(alpha: 0.25)
                          : AppColors.borderStrong),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _QuickAction extends StatefulWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.badge,
    required this.color,
    required this.iconColor,
    required this.borderColor,
    required this.index,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final String subtitle;
  final String badge;
  final Color color;
  final Color iconColor;
  final Color borderColor;
  final int index;
  final VoidCallback onTap;

  @override
  State<_QuickAction> createState() => _QuickActionState();
}

class _QuickActionState extends State<_QuickAction> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = widget.iconColor;
    final fg = isDark ? Color.lerp(accent, Colors.white, 0.3)! : accent;
    final bgTop = isDark
        ? Color.alphaBlend(accent.withValues(alpha: 0.2), AppColors.darkSurface)
        : widget.color;
    final bgBottom = isDark
        ? Color.alphaBlend(accent.withValues(alpha: 0.05), AppColors.darkSurface)
        : Colors.white;
    final border = isDark ? accent.withValues(alpha: 0.38) : widget.borderColor;
    final pillBg = isDark
        ? AppColors.darkSurface.withValues(alpha: 0.85)
        : Colors.white.withValues(alpha: 0.92);

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              widget.onTap();
            },
            onHighlightChanged: (v) => setState(() => _pressed = v),
            borderRadius: BorderRadius.circular(20),
            splashColor: accent.withValues(alpha: isDark ? 0.24 : 0.14),
            highlightColor: accent.withValues(alpha: isDark ? 0.12 : 0.06),
            child: Ink(
              width: 146,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [bgTop, bgBottom],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: border),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? AppColors.darkShadow : accent.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(19),
                child: Stack(
                  children: [
                    Positioned(
                      top: -20,
                      right: -20,
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accent.withValues(alpha: isDark ? 0.16 : 0.09),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              accent.withValues(alpha: isDark ? 0.9 : 0.8),
                              fg.withValues(alpha: 0.25),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 13, 12, 11),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color.lerp(accent, Colors.white, 0.14)!,
                                      accent,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(13),
                                  boxShadow: [
                                    BoxShadow(
                                      color: accent.withValues(alpha: isDark ? 0.35 : 0.28),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Icon(widget.icon, color: Colors.white, size: 20),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: pillBg,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: border),
                                ),
                                child: Text(
                                  widget.badge,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: fg,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 10,
                                      ),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            widget.label,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.1,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 1),
                          Text(
                            widget.subtitle,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                                  fontSize: 11.5,
                                ),
                            maxLines: 1,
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
      ),
    )
        .animate(delay: (90 + widget.index * 45).ms)
        .fadeIn(duration: 260.ms)
        .slideX(begin: 0.1, end: 0, curve: Curves.easeOutCubic);
  }
}

class _CategoryCard extends StatefulWidget {
  const _CategoryCard({
    required this.style,
    required this.count,
    required this.index,
    required this.onTap,
  });

  final EmergencyCategoryStyle style;
  final int? count;
  final int index;
  final VoidCallback onTap;

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final info = widget.style;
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
    )
        .animate(delay: (45 * widget.index).ms)
        .fadeIn(duration: 280.ms)
        .slideY(begin: 0.07, end: 0, curve: Curves.easeOutCubic);
  }
}

class _LabPreviewCard extends StatelessWidget {
  const _LabPreviewCard({
    required this.name,
    required this.address,
    required this.tests,
    required this.homeCollection,
    required this.onTap,
  });

  final String name;
  final String address;
  final List<String> tests;
  final bool homeCollection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tealFg = isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0F766E);
    final tealBg = isDark ? const Color(0xFF164E4A) : const Color(0xFFCCFBF1);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Ink(
          width: 260,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? const [Color(0xFF143533), AppColors.darkSurface]
                  : const [Color(0xFFE6FFFA), Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: isDark ? const Color(0xFF285F5B) : const Color(0xFF99F6E4)),
            boxShadow: [BoxShadow(color: isDark ? AppColors.darkShadow : const Color(0x0D0F766E), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: tealBg, borderRadius: BorderRadius.circular(12)),
                    child: Icon(Icons.biotech_rounded, color: tealFg),
                  ),
                  const SizedBox(width: 10),
                  const DemoPill(label: 'Sample'),
                ],
              ),
              const SizedBox(height: 12),
              Text(name, style: Theme.of(context).textTheme.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(address, style: Theme.of(context).textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 10),
              const Spacer(),
              Text(
                homeCollection ? '${tests.take(2).join(' • ')} • Home sample' : tests.take(3).join(' • '),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tealFg, fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HospitalPreviewCard extends StatelessWidget {
  const _HospitalPreviewCard({
    required this.name,
    required this.address,
    required this.status,
    required this.onTap,
  });
  final String name;
  final String address;
  final String status;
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
        child: Ink(
          width: 260,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? const [Color(0xFF152538), AppColors.darkSurface]
                  : const [Color(0xFFF3F8FF), Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: isDark ? const Color(0xFF28486B) : const Color(0xFFBFDBFE)),
            boxShadow: [BoxShadow(color: isDark ? AppColors.darkShadow : const Color(0x0D1D5FA6), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E3A5F) : const Color(0xFFDBEAFE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.local_hospital_rounded, color: isDark ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8)),
              ),
              const SizedBox(width: 10),
              const DemoPill(label: 'Sample'),
            ]),
            const SizedBox(height: 12),
            Text(name, style: Theme.of(context).textTheme.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(address, style: Theme.of(context).textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 10),
            const Spacer(),
            Text(
              status,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ]),
        ),
      ),
    );
  }
}

class _HeaderNavOption {
  const _HeaderNavOption({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;
}

class _HomeSearchAndTabsHeader extends StatelessWidget {
  const _HomeSearchAndTabsHeader({
    required this.hints,
    required this.height,
    required this.searchHeight,
    required this.onSearchTap,
    required this.tabs,
  });

  final List<String> hints;
  final double height;
  final double searchHeight;
  final VoidCallback onSearchTap;
  final List<_HeaderNavOption> tabs;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: height,
      child: Column(
        children: [
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: SizedBox(
              height: searchHeight,
              child: Material(
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                elevation: 0,
                child: InkWell(
                  onTap: onSearchTap,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
                      boxShadow: [BoxShadow(color: isDark ? AppColors.darkShadow : const Color(0x0D1A2E26), blurRadius: 10, offset: const Offset(0, 3))],
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded, color: isDark ? AppColors.darkPrimary : AppColors.primaryDark, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _RotatingSearchHint(
                            hints: hints,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                                ),
                          ),
                        ),
                        Icon(Icons.tune_rounded, color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                itemCount: tabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, index) => _HeaderNavItem(option: tabs[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RotatingSearchHint extends StatefulWidget {
  const _RotatingSearchHint({required this.hints, required this.style});

  final List<String> hints;
  final TextStyle? style;

  @override
  State<_RotatingSearchHint> createState() => _RotatingSearchHintState();
}

class _RotatingSearchHintState extends State<_RotatingSearchHint> {
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant _RotatingSearchHint oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hints.length != widget.hints.length) {
      _index = 0;
      _timer?.cancel();
      _startTimer();
    }
  }

  void _startTimer() {
    if (widget.hints.length <= 1) return;
    _timer = Timer.periodic(const Duration(milliseconds: 2600), (_) {
      if (!mounted) return;
      setState(() => _index = (_index + 1) % widget.hints.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentText = widget.hints.isEmpty ? '' : widget.hints[_index];
    return ClipRect(
      child: SizedBox(
        height: 24,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 420),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          layoutBuilder: (currentChild, previousChildren) {
            return Stack(
              alignment: Alignment.centerLeft,
              children: [
                ...previousChildren,
                if (currentChild != null) currentChild,
              ],
            );
          },
          transitionBuilder: (child, animation) {
            final isIncoming = child.key == ValueKey<int>(_index);
            final slide = Tween<Offset>(
              begin: isIncoming ? const Offset(0, 1.0) : const Offset(0, -1.0),
              end: Offset.zero,
            ).animate(animation);
            return SlideTransition(
              position: slide,
              child: FadeTransition(
                opacity: animation,
                child: child,
              ),
            );
          },
          child: Text(
            currentText,
            key: ValueKey<int>(_index),
            style: widget.style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

class _HeaderNavItem extends StatelessWidget {
  const _HeaderNavItem({required this.option});
  final _HeaderNavOption option;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? AppColors.darkTextPrimary : const Color(0xFF0B3523);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: option.onTap,
        borderRadius: BorderRadius.circular(12),
        splashColor: Colors.white.withValues(alpha: 0.25),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface.withValues(alpha: 0.9) : Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : Colors.white,
                  ),
                ),
                child: Icon(
                  option.icon,
                  size: 18,
                  color: option.accent,
                ),
              ),
              const SizedBox(height: 4),
              Flexible(
                child: Text(
                  option.label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        height: 1.15,
                        color: fg,
                        fontWeight: FontWeight.w700,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingHeartHandle {
  const _FloatingHeartHandle({required this.controller, required this.entry});
  final AnimationController controller;
  final OverlayEntry entry;
}

class _FloatingHeartButton extends StatefulWidget {
  const _FloatingHeartButton();

  @override
  State<_FloatingHeartButton> createState() => _FloatingHeartButtonState();
}

class _FloatingHeartButtonState extends State<_FloatingHeartButton> with TickerProviderStateMixin {
  static const _maxActiveHearts = 24;
  static const _heartColors = [
    AppColors.primary,
    AppColors.primaryDark,
    Color(0xFF34B37A),
    Color(0xFF56C596),
  ];

  final _random = math.Random();
  final List<_FloatingHeartHandle> _activeHearts = [];
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _pulseScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.22).chain(CurveTween(curve: Curves.easeOut)), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.22, end: 0.92).chain(CurveTween(curve: Curves.easeInOut)), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.92, end: 1.0).chain(CurveTween(curve: Curves.easeOut)), weight: 30),
    ]).animate(_pulseController);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    for (final handle in List.of(_activeHearts)) {
      if (handle.entry.mounted) handle.entry.remove();
      handle.controller.dispose();
    }
    _activeHearts.clear();
    super.dispose();
  }

  void _onTap() {
    HapticFeedback.lightImpact();
    _pulseController.forward(from: 0);

    final overlay = Overlay.maybeOf(context);
    final renderBox = context.findRenderObject() as RenderBox?;
    if (overlay == null || renderBox == null || !renderBox.hasSize) return;

    final origin = renderBox.localToGlobal(renderBox.size.center(Offset.zero));
    final available = _maxActiveHearts - _activeHearts.length;
    if (available <= 0) return;

    final count = math.min(6, available);
    for (var i = 0; i < count; i++) {
      _spawnHeart(overlay, origin, i);
    }
  }

  void _spawnHeart(OverlayState overlay, Offset origin, int index) {
    final durationMs = 950 + _random.nextInt(450);
    final controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: durationMs),
    );

    final size = 13.0 + _random.nextDouble() * 9.0;
    final color = _heartColors[_random.nextInt(_heartColors.length)];
    final rise = 95.0 + _random.nextDouble() * 75.0;
    final spread = (_random.nextDouble() - 0.5) * 64.0;
    final swayAmp = 8.0 + _random.nextDouble() * 14.0;
    final swayPhase = _random.nextDouble() * math.pi * 2;
    final baseTilt = (_random.nextDouble() - 0.5) * 0.5;
    final startDelay = index * 0.06;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) {
        return IgnorePointer(
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              final rawT = controller.value;
              if (rawT <= startDelay) return const SizedBox.shrink();
              final t = ((rawT - startDelay) / (1.0 - startDelay)).clamp(0.0, 1.0);
              final eased = Curves.easeOutCubic.transform(t);
              final y = origin.dy - (rise * eased);
              final x = origin.dx + (spread * eased) + math.sin(t * math.pi * 2 + swayPhase) * swayAmp;
              final opacity = t < 0.2
                  ? (t / 0.2)
                  : (1.0 - ((t - 0.2) / 0.8)).clamp(0.0, 1.0);
              final scale = t < 0.25
                  ? Curves.easeOutBack.transform(t / 0.25)
                  : 1.0 - (t - 0.25) * 0.25;
              final angle = baseTilt + math.sin(t * math.pi * 2 + swayPhase) * 0.14;

              return Stack(
                children: [
                  Positioned(
                    left: x - (size / 2),
                    top: y - (size / 2),
                    child: Opacity(
                      opacity: opacity,
                      child: Transform.rotate(
                        angle: angle,
                        child: Transform.scale(
                          scale: scale.clamp(0.0, 1.4),
                          child: Icon(
                            Icons.favorite_rounded,
                            color: color,
                            size: size,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );

    final handle = _FloatingHeartHandle(controller: controller, entry: entry);
    _activeHearts.add(handle);
    overlay.insert(entry);

    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _activeHearts.remove(handle);
        if (entry.mounted) entry.remove();
        controller.dispose();
      }
    });
    controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: 'Send floating green hearts',
      child: Material(
        color: isDark ? AppColors.darkSurface : Colors.white,
        shape: CircleBorder(side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border)),
        child: InkWell(
          onTap: _onTap,
          customBorder: const CircleBorder(),
          splashColor: isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft,
          highlightColor: isDark ? AppColors.darkSurfaceMuted : AppColors.mintSoft,
          child: SizedBox(
            width: 48,
            height: 48,
            child: ScaleTransition(
              scale: _pulseScale,
              child: Icon(Icons.favorite_rounded, color: isDark ? AppColors.darkPrimary : AppColors.primary, size: 24),
            ),
          ),
        ),
      ),
    );
  }
}
