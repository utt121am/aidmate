import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_cards.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../shared/providers/app_providers.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _id = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late final AnimationController _shakeController;
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  bool _acceptedTerms = true;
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
    _name.dispose();
    _id.dispose();
    _password.dispose();
    _confirm.dispose();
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
    if (!_acceptedTerms) {
      HapticFeedback.lightImpact();
      setState(() => _error = 'Please accept the demo terms and privacy notice to continue.');
      _triggerShake();
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    await ref.read(authControllerProvider.notifier).register(
          name: _name.text,
          identifier: _id.text,
          password: _password.text,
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

  void _onGoogleSignupTap() {
    HapticFeedback.selectionClick();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Google sign-up'),
        content: const Text(
          'Google OAuth will be connected once the backend is ready. For now, enter your details below to create a local demo session.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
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
              top: -60,
              left: -50,
              child: _SignupBlob(
                size: 200,
                color: Colors.white.withValues(alpha: isDark ? 0.06 : 0.24),
              ).animate().fadeIn(duration: 600.ms).scale(
                    begin: const Offset(0.75, 0.75),
                    end: const Offset(1, 1),
                    curve: Curves.easeOutCubic,
                  ),
            ),
            Positioned(
              top: 150,
              right: -70,
              child: _SignupBlob(
                size: 170,
                color: Colors.white.withValues(alpha: isDark ? 0.04 : 0.18),
              ).animate(delay: 120.ms).fadeIn(duration: 650.ms).scale(
                    begin: const Offset(0.7, 0.7),
                    end: const Offset(1, 1),
                    curve: Curves.easeOutCubic,
                  ),
            ),
            Positioned(
              bottom: -65,
              left: -35,
              child: _SignupBlob(
                size: 190,
                color: (isDark ? AppColors.darkPrimary : const Color(0xFF1F8F5F))
                    .withValues(alpha: isDark ? 0.12 : 0.14),
              ).animate(delay: 180.ms).fadeIn(duration: 700.ms).scale(
                    begin: const Offset(0.8, 0.8),
                    end: const Offset(1, 1),
                    curve: Curves.easeOutCubic,
                  ),
            ),

            SafeArea(
              child: Column(
                children: [
                  // Top bar with Back button, badge, and Bright/Dark toggle
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.lg, 0),
                    child: Row(
                      children: [
                        Material(
                          color: isDark ? AppColors.darkSurface : Colors.white.withValues(alpha: 0.9),
                          shape: CircleBorder(
                            side: BorderSide(color: isDark ? AppColors.darkBorder : Colors.white),
                          ),
                          child: IconButton(
                            onPressed: () => context.go(Routes.login),
                            icon: Icon(Icons.arrow_back_rounded, color: primaryText),
                            tooltip: l10n.t('login'),
                            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
                          ),
                        ).animate().fadeIn(duration: 280.ms).slideX(begin: -0.15, end: 0),
                        const SizedBox(width: 10),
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
                                'SIGN UP',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: primaryText,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.7,
                                    ),
                              ),
                            ],
                          ),
                        ).animate(delay: 60.ms).fadeIn(duration: 300.ms),
                        const Spacer(),
                        Material(
                          color: isDark ? AppColors.darkSurface : Colors.white.withValues(alpha: 0.9),
                          shape: CircleBorder(
                            side: BorderSide(color: isDark ? AppColors.darkBorder : Colors.white),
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
                        ).animate().fadeIn(duration: 280.ms).scale(begin: const Offset(0.85, 0.85), end: const Offset(1, 1)),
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
                              // Hero header
                              Column(
                                children: [
                                  Container(
                                    width: 68,
                                    height: 68,
                                    decoration: BoxDecoration(
                                      color: cardColor,
                                      borderRadius: BorderRadius.circular(22),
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
                                    child: const Center(child: AppLogo(size: 44)),
                                  )
                                      .animate()
                                      .fadeIn(duration: 320.ms)
                                      .scale(begin: const Offset(0.7, 0.7), end: const Offset(1, 1), curve: Curves.easeOutBack)
                                      .shimmer(delay: 600.ms, duration: 900.ms, color: AppColors.primarySoft.withValues(alpha: 0.5)),
                                  const SizedBox(height: 14),
                                  Text(
                                    l10n.t('createYourAccount'),
                                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          color: primaryText,
                                          fontWeight: FontWeight.w800,
                                        ),
                                    textAlign: TextAlign.center,
                                  )
                                      .animate(delay: 80.ms)
                                      .fadeIn(duration: 300.ms)
                                      .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic),
                                  const SizedBox(height: 6),
                                  Text(
                                    'This creates a local demo session only. No real account is sent to a server.',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: subText),
                                    textAlign: TextAlign.center,
                                  )
                                      .animate(delay: 130.ms)
                                      .fadeIn(duration: 300.ms),
                                ],
                              ),
                              const SizedBox(height: 20),

                              // Elevated signup card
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
                                            controller: _name,
                                            decoration: InputDecoration(
                                              labelText: l10n.t('fullName'),
                                              prefixIcon: Icon(Icons.badge_outlined, color: accent),
                                            ),
                                            validator: Validators.name,
                                            textInputAction: TextInputAction.next,
                                          )
                                              .animate(delay: 190.ms)
                                              .fadeIn(duration: 260.ms)
                                              .slideX(begin: -0.04, end: 0, curve: Curves.easeOutCubic),
                                          const SizedBox(height: 12),
                                          TextFormField(
                                            controller: _id,
                                            decoration: InputDecoration(
                                              labelText: l10n.t('emailOrPhone'),
                                              prefixIcon: Icon(Icons.alternate_email_rounded, color: accent),
                                            ),
                                            keyboardType: TextInputType.emailAddress,
                                            validator: Validators.emailOrPhone,
                                            textInputAction: TextInputAction.next,
                                          )
                                              .animate(delay: 230.ms)
                                              .fadeIn(duration: 260.ms)
                                              .slideX(begin: 0.04, end: 0, curve: Curves.easeOutCubic),
                                          const SizedBox(height: 12),
                                          TextFormField(
                                            controller: _password,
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
                                                    key: ValueKey('pw-$_obscure'),
                                                  ),
                                                ),
                                                tooltip: _obscure ? 'Show password' : 'Hide password',
                                              ),
                                            ),
                                            validator: Validators.password,
                                            textInputAction: TextInputAction.next,
                                          )
                                              .animate(delay: 270.ms)
                                              .fadeIn(duration: 260.ms)
                                              .slideX(begin: -0.04, end: 0, curve: Curves.easeOutCubic),
                                          const SizedBox(height: 12),
                                          TextFormField(
                                            controller: _confirm,
                                            obscureText: _obscureConfirm,
                                            decoration: InputDecoration(
                                              labelText: l10n.t('confirmPassword'),
                                              prefixIcon: Icon(Icons.verified_outlined, color: accent),
                                              suffixIcon: IconButton(
                                                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                                                icon: AnimatedSwitcher(
                                                  duration: const Duration(milliseconds: 200),
                                                  transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                                                  child: Icon(
                                                    _obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                                    key: ValueKey('cpw-$_obscureConfirm'),
                                                  ),
                                                ),
                                                tooltip: _obscureConfirm ? 'Show password' : 'Hide password',
                                              ),
                                            ),
                                            validator: (v) => Validators.confirmPassword(v, _password.text),
                                            onFieldSubmitted: (_) => _submit(),
                                          )
                                              .animate(delay: 310.ms)
                                              .fadeIn(duration: 260.ms)
                                              .slideX(begin: 0.04, end: 0, curve: Curves.easeOutCubic),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    CheckboxListTile(
                                      value: _acceptedTerms,
                                      onChanged: (v) => setState(() {
                                        _acceptedTerms = v ?? false;
                                        if (_acceptedTerms) _error = null;
                                      }),
                                      contentPadding: EdgeInsets.zero,
                                      controlAffinity: ListTileControlAffinity.leading,
                                      activeColor: accent,
                                      dense: true,
                                      title: Text(
                                        'I understand this is a local demo prototype and not medical advice.',
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ).animate(delay: 340.ms).fadeIn(duration: 240.ms),
                                    const SizedBox(height: 10),
                                    AidMatePrimaryButton(
                                      label: l10n.t('createAccount'),
                                      icon: Icons.person_add_alt_1_rounded,
                                      isLoading: _loading,
                                      onPressed: _submit,
                                    )
                                        .animate(delay: 370.ms)
                                        .fadeIn(duration: 260.ms)
                                        .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic),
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
                                    ).animate(delay: 400.ms).fadeIn(duration: 220.ms),
                                    const SizedBox(height: 14),
                                    GoogleSignInButton(
                                      label: l10n.t('continueWithGoogle'),
                                      onPressed: _loading ? null : _onGoogleSignupTap,
                                    )
                                        .animate(delay: 430.ms)
                                        .fadeIn(duration: 260.ms)
                                        .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic),
                                  ],
                                ),
                              )
                                  .animate(controller: _shakeController, autoPlay: false)
                                  .shakeX(amount: 6, hz: 5, duration: 340.ms)
                                  .animate(delay: 160.ms)
                                  .fadeIn(duration: 340.ms)
                                  .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic),
                              const SizedBox(height: 14),

                              // Already have account link
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    l10n.t('haveAccount'),
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: subText),
                                  ),
                                  TextButton(
                                    onPressed: () => context.go(Routes.login),
                                    child: Text(
                                      l10n.t('login'),
                                      style: TextStyle(color: primaryText, fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                ],
                              ).animate(delay: 470.ms).fadeIn(duration: 260.ms),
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

class _SignupBlob extends StatelessWidget {
  const _SignupBlob({required this.size, required this.color});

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
