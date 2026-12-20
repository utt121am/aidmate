import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_cards.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../shared/providers/app_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AnimationController _shakeController;
  bool _obscure = true;
  bool _loading = false;
  bool _demoFilled = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _triggerShake() {
    _shakeController.forward(from: 0);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.lightImpact();
      _triggerShake();
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    await ref.read(authControllerProvider.notifier).login(
          identifier: _idController.text,
          password: _passwordController.text,
        );
    if (!mounted) return;
    final auth = ref.read(authControllerProvider);
    setState(() => _loading = false);
    auth.whenOrNull(
      data: (user) {
        if (user != null) context.go(Routes.home);
      },
      error: (e, _) {
        setState(() => _error = e.toString());
        _triggerShake();
      },
    );
  }

  void _fillDemo() {
    HapticFeedback.selectionClick();
    _idController.text = AppConstants.demoEmail;
    _passwordController.text = AppConstants.demoPassword;
    setState(() {
      _error = null;
      _demoFilled = true;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Demo credentials filled! Tap "Log in" to explore.'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkSurface : Colors.white;
    final cardBorder = isDark ? AppColors.darkBorder : const Color(0xFFBFE8D3);
    final primaryText = isDark ? AppColors.darkTextPrimary : const Color(0xFF062819);
    final subText = isDark ? const Color(0xFFB4E8CD) : const Color(0xFF0B3F28);
    final mutedText = isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final accent = isDark ? AppColors.darkPrimary : AppColors.primaryDark;
    final softBg = isDark ? AppColors.darkSurfaceMuted : const Color(0xFFECFBF3);
    final softBorder = isDark ? AppColors.darkBorderStrong : const Color(0xFFBCE6D0);

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF0D5B3E), Color(0xFF0B261C), Color(0xFF071711)]
                : const [Color(0xFF42CF88), Color(0xFF91E7BA), Color(0xFFD9F4E6)],
            stops: const [0, 0.36, 1],
          ),
        ),
        child: Stack(
          children: [
            // Decorative ambient healthcare shapes
            Positioned(
              top: -70,
              right: -50,
              child: _AmbientBlob(
                size: 210,
                color: Colors.white.withValues(alpha: isDark ? 0.06 : 0.24),
              ).animate().fadeIn(duration: 600.ms).scale(
                    begin: const Offset(0.75, 0.75),
                    end: const Offset(1, 1),
                    curve: Curves.easeOutCubic,
                  ),
            ),
            Positioned(
              top: 120,
              left: -65,
              child: _AmbientBlob(
                size: 160,
                color: Colors.white.withValues(alpha: isDark ? 0.04 : 0.18),
              ).animate(delay: 120.ms).fadeIn(duration: 650.ms).scale(
                    begin: const Offset(0.7, 0.7),
                    end: const Offset(1, 1),
                    curve: Curves.easeOutCubic,
                  ),
            ),
            Positioned(
              bottom: -60,
              right: -30,
              child: _AmbientBlob(
                size: 180,
                color: (isDark ? AppColors.darkPrimary : const Color(0xFF1F8F5F))
                    .withValues(alpha: isDark ? 0.12 : 0.14),
              ).animate(delay: 200.ms).fadeIn(duration: 700.ms).scale(
                    begin: const Offset(0.8, 0.8),
                    end: const Offset(1, 1),
                    curve: Curves.easeOutCubic,
                  ),
            ),

            // Foreground content
            SafeArea(
              child: Column(
                children: [
                  // Top bar with quick theme toggle
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: isDark ? 0.12 : 0.55),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: isDark ? 0.16 : 0.7),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const AppLogo(size: 16),
                              const SizedBox(width: 6),
                              Text(
                                'AIDMATE CARE',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: primaryText,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.6,
                                    ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(duration: 320.ms).slideX(begin: -0.1, end: 0, curve: Curves.easeOutCubic),
                        const Spacer(),
                        Material(
                          color: isDark ? AppColors.darkSurface : Colors.white.withValues(alpha: 0.9),
                          shape: CircleBorder(
                            side: BorderSide(
                              color: isDark ? AppColors.darkBorder : Colors.white,
                            ),
                          ),
                          child: IconButton(
                            onPressed: () => ref
                                .read(themeModeProvider.notifier)
                                .toggleLightDark(Theme.of(context).brightness),
                            icon: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 280),
                              transitionBuilder: (child, anim) => RotationTransition(
                                turns: Tween<double>(begin: 0.75, end: 1.0).animate(anim),
                                child: ScaleTransition(scale: anim, child: child),
                              ),
                              child: Icon(
                                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                                key: ValueKey(isDark),
                                color: isDark ? const Color(0xFFFBBF24) : primaryText,
                              ),
                            ),
                            tooltip: isDark ? l10n.t('lightMode') : l10n.t('darkMode'),
                            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
                          ),
                        ).animate().fadeIn(duration: 320.ms).scale(begin: const Offset(0.85, 0.85), end: const Offset(1, 1)),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Brand hero header
                              Column(
                                children: [
                                  Container(
                                    width: 72,
                                    height: 72,
                                    decoration: BoxDecoration(
                                      color: cardColor,
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: isDark ? 0.14 : 0.9),
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: isDark ? AppColors.darkShadow : const Color(0x280B3B26),
                                          blurRadius: 22,
                                          offset: const Offset(0, 10),
                                        ),
                                      ],
                                    ),
                                    child: const Center(child: AppLogo(size: 48)),
                                  )
                                      .animate()
                                      .fadeIn(duration: 340.ms)
                                      .scale(begin: const Offset(0.7, 0.7), end: const Offset(1, 1), curve: Curves.easeOutBack)
                                      .shimmer(delay: 650.ms, duration: 900.ms, color: AppColors.primarySoft.withValues(alpha: 0.5)),
                                  const SizedBox(height: 16),
                                  Text(
                                    l10n.t('welcomeBack'),
                                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          color: primaryText,
                                          fontWeight: FontWeight.w800,
                                        ),
                                    textAlign: TextAlign.center,
                                  )
                                      .animate(delay: 80.ms)
                                      .fadeIn(duration: 300.ms)
                                      .slideY(begin: 0.12, end: 0, curve: Curves.easeOutCubic),
                                  const SizedBox(height: 6),
                                  Text(
                                    l10n.t('signInToContinue'),
                                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: subText),
                                    textAlign: TextAlign.center,
                                  )
                                      .animate(delay: 130.ms)
                                      .fadeIn(duration: 300.ms)
                                      .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic),
                                ],
                              ),
                              const SizedBox(height: 22),

                              // Main elevated login card
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                decoration: BoxDecoration(
                                  color: cardColor,
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                                  border: Border.all(color: cardBorder),
                                  boxShadow: [
                                    BoxShadow(
                                      color: isDark ? AppColors.darkShadow : const Color(0x1E0B3B26),
                                      blurRadius: 28,
                                      offset: const Offset(0, 12),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    AnimatedSize(
                                      duration: const Duration(milliseconds: 220),
                                      curve: Curves.easeOutCubic,
                                      child: _error != null
                                          ? Padding(
                                              padding: const EdgeInsets.only(bottom: 16),
                                              child: InfoBanner(
                                                message: _error!,
                                                icon: Icons.error_outline_rounded,
                                                color: AppColors.emergency,
                                                background: AppColors.emergencySoft,
                                              ).animate().fadeIn(duration: 200.ms).slideY(begin: -0.1, end: 0),
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                    Form(
                                      key: _formKey,
                                      child: Column(
                                        children: [
                                          TextFormField(
                                            controller: _idController,
                                            decoration: InputDecoration(
                                              labelText: l10n.t('emailOrPhone'),
                                              prefixIcon: Icon(Icons.person_outline_rounded, color: accent),
                                            ),
                                            keyboardType: TextInputType.emailAddress,
                                            textInputAction: TextInputAction.next,
                                            validator: Validators.emailOrPhone,
                                          )
                                              .animate(delay: 220.ms)
                                              .fadeIn(duration: 280.ms)
                                              .slideX(begin: -0.04, end: 0, curve: Curves.easeOutCubic),
                                          const SizedBox(height: 14),
                                          TextFormField(
                                            controller: _passwordController,
                                            obscureText: _obscure,
                                            decoration: InputDecoration(
                                              labelText: l10n.t('password'),
                                              prefixIcon: Icon(Icons.lock_outline_rounded, color: accent),
                                              suffixIcon: IconButton(
                                                onPressed: () => setState(() => _obscure = !_obscure),
                                                icon: AnimatedSwitcher(
                                                  duration: const Duration(milliseconds: 200),
                                                  transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                                                  child: Icon(
                                                    _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                                    key: ValueKey(_obscure),
                                                  ),
                                                ),
                                                tooltip: _obscure ? 'Show password' : 'Hide password',
                                              ),
                                            ),
                                            validator: Validators.password,
                                            onFieldSubmitted: (_) => _submit(),
                                          )
                                              .animate(delay: 270.ms)
                                              .fadeIn(duration: 280.ms)
                                              .slideX(begin: 0.04, end: 0, curve: Curves.easeOutCubic),
                                        ],
                                      ),
                                    ),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: () {
                                          showDialog<void>(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: Text(l10n.t('forgotPassword')),
                                              content: const Text(
                                                'Password reset will be available when the backend is connected. For now, use the demo account.',
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.pop(context),
                                                  child: const Text('OK'),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                        child: Text(l10n.t('forgotPassword')),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    AidMatePrimaryButton(
                                      label: l10n.t('login'),
                                      icon: Icons.login_rounded,
                                      isLoading: _loading,
                                      onPressed: _submit,
                                    )
                                        .animate(delay: 320.ms)
                                        .fadeIn(duration: 280.ms)
                                        .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Expanded(child: Divider(color: isDark ? AppColors.darkBorder : AppColors.border)),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 12),
                                          child: Text(
                                            'OR',
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 0.8,
                                                  color: mutedText,
                                                ),
                                          ),
                                        ),
                                        Expanded(child: Divider(color: isDark ? AppColors.darkBorder : AppColors.border)),
                                      ],
                                    ).animate(delay: 360.ms).fadeIn(duration: 240.ms),
                                    const SizedBox(height: 14),
                                    GoogleSignInButton(
                                      label: l10n.t('continueWithGoogle'),
                                      onPressed: _loading
                                          ? null
                                          : () {
                                              HapticFeedback.selectionClick();
                                              ScaffoldMessenger.of(context)
                                                ..hideCurrentSnackBar()
                                                ..showSnackBar(
                                                  const SnackBar(
                                                    content: Text('Complete your account details below to continue.'),
                                                    duration: Duration(seconds: 2),
                                                  ),
                                                );
                                              context.go(Routes.register);
                                            },
                                    )
                                        .animate(delay: 380.ms)
                                        .fadeIn(duration: 280.ms)
                                        .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic),
                                    const SizedBox(height: 10),
                                    AidMateSecondaryButton(
                                      label: l10n.t('demoLogin'),
                                      icon: _demoFilled ? Icons.check_circle_rounded : Icons.science_outlined,
                                      onPressed: _loading ? null : _fillDemo,
                                    )
                                        .animate(delay: 420.ms)
                                        .fadeIn(duration: 280.ms)
                                        .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic),
                                  ],
                                ),
                              )
                                  .animate(controller: _shakeController, autoPlay: false)
                                  .shakeX(amount: 6, hz: 5, duration: 340.ms)
                                  .animate(delay: 170.ms)
                                  .fadeIn(duration: 340.ms)
                                  .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic),
                              const SizedBox(height: 16),

                              // Helpful tappable demo credentials card
                              Material(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                                child: InkWell(
                                  onTap: _loading ? null : _fillDemo,
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                                  child: Ink(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(AppSpacing.md),
                                    decoration: BoxDecoration(
                                      color: softBg,
                                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                                      border: Border.all(
                                        color: _demoFilled ? accent : softBorder,
                                        width: _demoFilled ? 1.4 : 1,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              _demoFilled ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                                              size: 18,
                                              color: accent,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                l10n.t('demoCredentials'),
                                                style: Theme.of(context).textTheme.titleSmall,
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: accent.withValues(alpha: 0.14),
                                                borderRadius: BorderRadius.circular(999),
                                              ),
                                              child: Text(
                                                _demoFilled ? 'Filled!' : 'Tap to fill',
                                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                      color: accent,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        SelectableText(
                                          'Email: ${AppConstants.demoEmail}',
                                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        SelectableText(
                                          'Password: ${AppConstants.demoPassword}',
                                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Local demo only. No real account is created or contacted.',
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                                  .animate(delay: 420.ms)
                                  .fadeIn(duration: 320.ms)
                                  .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic),
                              const SizedBox(height: 14),

                              // Create account row
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    l10n.t('noAccount'),
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: subText),
                                  ),
                                  TextButton(
                                    onPressed: () => context.go(Routes.register),
                                    child: Text(
                                      l10n.t('register'),
                                      style: TextStyle(color: primaryText, fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                ],
                              ).animate(delay: 470.ms).fadeIn(duration: 280.ms),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmbientBlob extends StatelessWidget {
  const _AmbientBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
