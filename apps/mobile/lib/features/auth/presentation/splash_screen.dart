import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../shared/providers/app_providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _goNext());
  }

  Future<void> _goNext() async {
    if (_navigated || !mounted) return;
    final auth = ref.read(authControllerProvider);
    if (auth.isLoading) return;

    // Brief branded splash delay.
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (_navigated || !mounted) return;

    final seenOnboarding = ref.read(onboardingSeenProvider);
    final user = ref.read(authControllerProvider).asData?.value;
    _navigated = true;

    if (!seenOnboarding) {
      context.go(Routes.onboarding);
      return;
    }
    if (user == null) {
      context.go(Routes.login);
      return;
    }
    context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Also react if auth resolves after splash is shown.
    ref.listen(authControllerProvider, (_, __) {
      if (mounted) _goNext();
    });

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Container(
                width: 72,
                height: 72,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: Offset(0, 6)),
                  ],
                ),
                child: const AppLogo(size: 52),
              ),
              const SizedBox(height: 24),
              Text(l10n.t('appName'), style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 8),
              Text(l10n.t('tagline'), style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 24),
              const _ValueRow(icon: Icons.emergency_rounded, text: 'Emergency help is always easy to find.'),
              const SizedBox(height: 10),
              const _ValueRow(icon: Icons.menu_book_rounded, text: 'Simple first-aid guidance in plain language.'),
              const SizedBox(height: 10),
              const _ValueRow(icon: Icons.verified_user_outlined, text: 'Demo mode uses sample data only. No fake emergency actions.'),
              const Spacer(),
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 16),
              Text(
                l10n.t('disclaimer'),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 20, color: AppColors.primary),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary))),
    ]);
  }
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  final _pages = const [
    _OnboardPage(
      icon: Icons.emergency_share_rounded,
      title: 'Get help fast',
      body: 'See emergency actions right away. AidMate keeps urgent options visible and simple.',
    ),
    _OnboardPage(
      icon: Icons.healing_rounded,
      title: 'Simple first-aid guidance',
      body: 'Browse easy-to-read topics. This prototype shows demo content only and is not medical instruction.',
    ),
    _OnboardPage(
      icon: Icons.privacy_tip_outlined,
      title: 'Your choice, your privacy',
      body: 'Permissions are asked only when you use a feature. Demo mode uses local sample data on this device.',
    ),
  ];

  Future<void> _finish() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(StorageKeys.onboardingSeen, true);
    ref.read(onboardingSeenProvider.notifier).state = true;
    if (mounted) context.go(Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: _finish, child: Text(l10n.t('skip'))),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => _pages[i],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (i) {
                  final active = i == _index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : AppColors.borderStrong,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              AidMatePrimaryButton(
                label: _index == _pages.length - 1 ? l10n.t('getStarted') : l10n.t('next'),
                icon: _index == _pages.length - 1 ? Icons.check_rounded : Icons.arrow_forward_rounded,
                onPressed: () async {
                  if (_index == _pages.length - 1) {
                    await _finish();
                  } else {
                    await _controller.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  const _OnboardPage({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconBg = isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft;
    final iconFg = isDark ? AppColors.darkPrimary : AppColors.primary;
    final bodyColor = isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: (constraints.maxHeight - AppSpacing.sm * 2).clamp(0.0, double.infinity)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(36)),
                child: Icon(icon, size: 56, color: iconFg),
              ),
              const SizedBox(height: 32),
              Text(title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Text(body, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: bodyColor), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
