import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_scroll_effects.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_cards.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../shared/providers/app_providers.dart';

class _LocalDemoContact {
  const _LocalDemoContact({required this.name, required this.phone});
  final String name;
  final String phone;
}

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  // Local demo-only state (never uploaded to a server).
  String? _bloodGroup;
  String? _allergies;
  String? _medications;
  final List<_LocalDemoContact> _contacts = [];

  int get _completedMedicalCount {
    var count = 0;
    if (_bloodGroup != null && _bloodGroup!.isNotEmpty) count++;
    if (_allergies != null && _allergies!.isNotEmpty) count++;
    if (_medications != null && _medications!.isNotEmpty) count++;
    return count;
  }

  String _initialsFor(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'D';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String _languageLabel(String code) {
    switch (code) {
      case 'bn':
        return 'বাংলা';
      case 'hi':
        return 'हिन्दी';
      default:
        return 'English';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = ref.watch(authControllerProvider).asData?.value;
    final locale = ref.watch(localeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : Colors.white;
    final border = isDark ? AppColors.darkBorder : AppColors.border;
    final displayName = user?.name ?? 'Demo User';
    final completion = _completedMedicalCount / 3.0;
    final percent = (completion * 100).round();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(l10n.t('profile')),
        actions: [
          IconButton(
            onPressed: () => context.push(Routes.settings),
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.t('settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedScrollEffects(
          accentColors: const [Color(0xFF7C3AED), Color(0xFF1F8F5F), Color(0xFF0D9488)],
          child: AidMateRefreshIndicator(
            color: const Color(0xFF7C3AED),
            onRefresh: () async {
              ref.invalidate(authControllerProvider);
              try {
                await ref.read(authControllerProvider.future);
              } catch (_) {}
            },
            child: ListView(
              physics: aidMateRefreshPhysics,
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                // Animated Profile Hero Card
                _ProfileHeroCard(
                  initials: _initialsFor(displayName),
                  name: displayName,
                  identifier: user?.identifier ?? 'Local demo session',
                  isDemo: user?.isDemo == true,
                  completedCount: _completedMedicalCount,
                  completion: completion,
                  percent: percent,
                  onSettingsTap: () => context.push(Routes.settings),
                ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
                const SizedBox(height: 16),

                // Quick Access Tiles Row
                Row(
                  children: [
                    Expanded(
                      child: _QuickShortcutTile(
                        icon: Icons.local_hospital_outlined,
                        label: 'Hospitals',
                        color: const Color(0xFF2563EB),
                        onTap: () => context.push(Routes.hospitals),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickShortcutTile(
                        icon: Icons.biotech_outlined,
                        label: 'Test labs',
                        color: const Color(0xFF0F766E),
                        onTap: () => context.push(Routes.labs),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickShortcutTile(
                        icon: Icons.tune_rounded,
                        label: l10n.t('settings'),
                        color: const Color(0xFF7C3AED),
                        onTap: () => context.push(Routes.settings),
                      ),
                    ),
                  ],
                ).animate(delay: 60.ms).fadeIn(duration: 280.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
                const SizedBox(height: 16),

                // Quick Preferences Strip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(color: border),
                    boxShadow: [
                      BoxShadow(
                        color: isDark ? AppColors.darkShadow : AppColors.shadow,
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF2C234A) : const Color(0xFFF3E8FF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 260),
                              transitionBuilder: (child, anim) => RotationTransition(
                                turns: Tween<double>(begin: 0.75, end: 1.0).animate(anim),
                                child: FadeTransition(opacity: anim, child: child),
                              ),
                              child: Icon(
                                isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                                key: ValueKey('pref-theme-$isDark'),
                                size: 20,
                                color: isDark ? const Color(0xFFC4B5FD) : const Color(0xFF7C3AED),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.t('appearance'), style: Theme.of(context).textTheme.titleSmall),
                                Text(
                                  isDark ? l10n.t('darkMode') : l10n.t('lightMode'),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: isDark,
                            activeTrackColor: AppColors.darkPrimary,
                            onChanged: (_) {
                              HapticFeedback.selectionClick();
                              ref.read(themeModeProvider.notifier).toggleLightDark(Theme.of(context).brightness);
                            },
                          ),
                        ],
                      ),
                      Divider(height: 18, color: border),
                      InkWell(
                        onTap: () => context.push(Routes.settings),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF153732) : const Color(0xFFE6FFFA),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.translate_rounded,
                                  size: 20,
                                  color: isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0F766E),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(l10n.t('language'), style: Theme.of(context).textTheme.titleSmall),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.darkSurfaceMuted : AppColors.mintSoft,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _languageLabel(locale.languageCode),
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate(delay: 110.ms).fadeIn(duration: 280.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
                const SizedBox(height: 22),

                // Medical Profile Section
                SectionHeader(
                  title: l10n.t('medicalProfile'),
                  subtitle: 'Optional demo preview. Not uploaded to any server.',
                ),
                const SizedBox(height: 12),
                _AnimatedInfoTile(
                  icon: Icons.bloodtype_rounded,
                  accent: const Color(0xFFDC2626),
                  title: 'Blood group',
                  value: _bloodGroup ?? 'Not set (optional)',
                  isSet: _bloodGroup != null,
                  onTap: _showBloodGroupSheet,
                ).animate(delay: 140.ms).fadeIn(duration: 260.ms).slideX(begin: 0.04, end: 0, curve: Curves.easeOutCubic),
                _AnimatedInfoTile(
                  icon: Icons.warning_amber_rounded,
                  accent: const Color(0xFFD97706),
                  title: 'Allergies',
                  value: _allergies ?? 'Not set (optional)',
                  isSet: _allergies != null,
                  onTap: () => _showTextFieldSheet(
                    title: 'Allergies (demo)',
                    label: 'Known allergies',
                    hint: 'e.g. Penicillin, peanuts',
                    initialValue: _allergies,
                    onSave: (val) => setState(() => _allergies = val),
                  ),
                ).animate(delay: 185.ms).fadeIn(duration: 260.ms).slideX(begin: 0.04, end: 0, curve: Curves.easeOutCubic),
                _AnimatedInfoTile(
                  icon: Icons.medication_rounded,
                  accent: const Color(0xFF2563EB),
                  title: 'Medications',
                  value: _medications ?? 'Not set (optional)',
                  isSet: _medications != null,
                  onTap: () => _showTextFieldSheet(
                    title: 'Medications (demo)',
                    label: 'Regular medications',
                    hint: 'e.g. Inhaler, vitamin D',
                    initialValue: _medications,
                    onSave: (val) => setState(() => _medications = val),
                  ),
                ).animate(delay: 230.ms).fadeIn(duration: 260.ms).slideX(begin: 0.04, end: 0, curve: Curves.easeOutCubic),
                const SizedBox(height: 14),

                // Emergency Contacts Section
                SectionHeader(
                  title: l10n.t('contacts'),
                  subtitle: 'Emergency contacts are not accessed without your action.',
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(color: border),
                    boxShadow: [
                      BoxShadow(
                        color: isDark ? AppColors.darkShadow : AppColors.shadow,
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      AnimatedSize(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        child: _contacts.isEmpty
                            ? const _ContactRow(
                                name: 'Add a trusted contact',
                                detail: 'No contacts added. This is a frontend prototype.',
                              )
                            : Column(
                                children: _contacts.asMap().entries.map((entry) {
                                  final i = entry.key;
                                  final c = entry.value;
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: i == _contacts.length - 1 ? 0 : 10),
                                    child: _ContactRow(
                                      name: c.name,
                                      detail: '${c.phone} • Demo only',
                                      onRemove: () {
                                        HapticFeedback.selectionClick();
                                        setState(() => _contacts.removeAt(i));
                                      },
                                    ),
                                  ).animate().fadeIn(duration: 220.ms).slideY(begin: 0.05, end: 0);
                                }).toList(),
                              ),
                      ),
                      const SizedBox(height: 14),
                      AidMateSecondaryButton(
                        label: 'Add emergency contact',
                        icon: Icons.person_add_alt_1_rounded,
                        onPressed: () => _showAddContact(context),
                      ),
                    ],
                  ),
                ).animate(delay: 260.ms).fadeIn(duration: 280.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
                const SizedBox(height: 20),

                const InfoBanner(
                  message: 'Your medical details and emergency contacts are sensitive. In this demo, nothing is uploaded to a server.',
                ),
                const SizedBox(height: 16),

                // Styled Sign Out Button
                OutlinedButton.icon(
                  onPressed: () => _confirmLogout(context, ref),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    foregroundColor: isDark ? AppColors.darkEmergency : AppColors.emergency,
                    side: BorderSide(
                      color: isDark ? const Color(0xFF6B2A30) : const Color(0xFFFCA5A5),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(l10n.t('logout'), style: const TextStyle(fontWeight: FontWeight.w700)),
                ).animate(delay: 300.ms).fadeIn(duration: 260.ms),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showBloodGroupSheet() {
    const options = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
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
            Text('Blood group (demo)', style: Theme.of(sheetContext).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              'Stored only in memory for this demo session — never uploaded.',
              style: Theme.of(sheetContext).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: options.map((bg) {
                final selected = _bloodGroup == bg;
                return ChoiceChip(
                  label: Text(bg, style: const TextStyle(fontWeight: FontWeight.w700)),
                  selected: selected,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _bloodGroup = selected ? null : bg);
                    Navigator.pop(sheetContext);
                  },
                );
              }).toList(),
            ),
            if (_bloodGroup != null) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () {
                  setState(() => _bloodGroup = null);
                  Navigator.pop(sheetContext);
                },
                icon: const Icon(Icons.clear_rounded, size: 18),
                label: const Text('Clear selection'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showTextFieldSheet({
    required String title,
    required String label,
    required String hint,
    required String? initialValue,
    required ValueChanged<String?> onSave,
  }) {
    final controller = TextEditingController(text: initialValue ?? '');
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(sheetContext).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              'Demo preview only — stays on this screen session and is not uploaded.',
              style: Theme.of(sheetContext).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(labelText: label, hintText: hint),
            ),
            const SizedBox(height: 16),
            AidMatePrimaryButton(
              label: 'Save (demo)',
              icon: Icons.check_rounded,
              onPressed: () {
                final v = controller.text.trim();
                onSave(v.isEmpty ? null : v);
                Navigator.pop(sheetContext);
              },
            ),
          ],
        ),
      ),
    ).whenComplete(controller.dispose);
  }

  void _showAddContact(BuildContext context) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add emergency contact', style: Theme.of(sheetContext).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Prototype only. Contacts are not saved to a backend and the app will not message/call contacts automatically.',
              style: Theme.of(sheetContext).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Contact name',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            AidMatePrimaryButton(
              label: 'Save (demo)',
              icon: Icons.check_rounded,
              onPressed: () {
                final name = nameController.text.trim();
                final phone = phoneController.text.trim();
                Navigator.pop(sheetContext);
                if (name.isEmpty && phone.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Contact saving is not available in this demo.')),
                  );
                  return;
                }
                setState(() {
                  _contacts.add(_LocalDemoContact(
                    name: name.isEmpty ? 'Trusted contact' : name,
                    phone: phone.isEmpty ? 'No number' : phone,
                  ));
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Added locally for demo preview only.')),
                );
              },
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      nameController.dispose();
      phoneController.dispose();
    });
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.t('signOut')),
        content: Text(l10n.t('signOutConfirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.t('cancel'))),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go(Routes.login);
            },
            child: Text(l10n.t('logout')),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeroCard extends StatelessWidget {
  const _ProfileHeroCard({
    required this.initials,
    required this.name,
    required this.identifier,
    required this.isDemo,
    required this.completedCount,
    required this.completion,
    required this.percent,
    required this.onSettingsTap,
  });

  final String initials;
  final String name;
  final String identifier;
  final bool isDemo;
  final int completedCount;
  final double completion;
  final int percent;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryFg = isDark ? const Color(0xFFC4B5FD) : const Color(0xFF5B21B6);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF231D42), Color(0xFF133329)]
              : const [Color(0xFFF3ECFF), Color(0xFFE7F9F0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF42357A) : const Color(0xFFDDD6FE),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? AppColors.darkShadow : const Color(0x167C3AED),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Stack(
          children: [
            Positioned(
              top: -28,
              right: -28,
              child: Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF7C3AED).withValues(alpha: isDark ? 0.16 : 0.09),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Gradient ringed avatar with pop-in scale
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF7C3AED), Color(0xFF1F8F5F)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
                          child: Text(
                            initials,
                            style: TextStyle(
                              color: primaryFg,
                              fontWeight: FontWeight.w800,
                              fontSize: 21,
                            ),
                          ),
                        ),
                      ).animate().scale(begin: const Offset(0.84, 0.84), end: const Offset(1, 1), duration: 340.ms, curve: Curves.easeOutBack),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              identifier,
                              style: Theme.of(context).textTheme.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (isDemo) ...[
                              const SizedBox(height: 8),
                              const DemoPill(label: 'Demo account'),
                            ],
                          ],
                        ),
                      ),
                      Material(
                        color: isDark
                            ? AppColors.darkSurface.withValues(alpha: 0.75)
                            : Colors.white.withValues(alpha: 0.88),
                        shape: const CircleBorder(),
                        child: IconButton(
                          onPressed: onSettingsTap,
                          icon: Icon(Icons.edit_outlined, size: 19, color: primaryFg),
                          tooltip: 'Open settings',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Medical card readiness (demo)',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        '$percent% • $completedCount/3',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: primaryFg,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      height: 7,
                      color: isDark ? Colors.white12 : Colors.white.withValues(alpha: 0.8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: completion),
                          duration: const Duration(milliseconds: 340),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) => FractionallySizedBox(
                            widthFactor: value,
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Color(0xFF7C3AED), Color(0xFF1F8F5F)],
                                ),
                                borderRadius: BorderRadius.all(Radius.circular(999)),
                              ),
                            ),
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

class _QuickShortcutTile extends StatefulWidget {
  const _QuickShortcutTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  State<_QuickShortcutTile> createState() => _QuickShortcutTileState();
}

class _QuickShortcutTileState extends State<_QuickShortcutTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? Color.lerp(widget.color, Colors.white, 0.3)! : widget.color;
    final bg = isDark
        ? Color.alphaBlend(widget.color.withValues(alpha: 0.14), AppColors.darkSurface)
        : Colors.white;

    return AnimatedScale(
      scale: _pressed ? 0.94 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            widget.onTap();
          },
          onHighlightChanged: (v) => setState(() => _pressed = v),
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: widget.color.withValues(alpha: isDark ? 0.34 : 0.22),
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark ? AppColors.darkShadow : widget.color.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: widget.color.withValues(alpha: isDark ? 0.24 : 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(widget.icon, color: fg, size: 20),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedInfoTile extends StatefulWidget {
  const _AnimatedInfoTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.value,
    required this.isSet,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String value;
  final bool isSet;
  final VoidCallback onTap;

  @override
  State<_AnimatedInfoTile> createState() => _AnimatedInfoTileState();
}

class _AnimatedInfoTileState extends State<_AnimatedInfoTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? Color.lerp(widget.accent, Colors.white, 0.28)! : widget.accent;
    final surface = isDark ? AppColors.darkSurface : Colors.white;
    final border = widget.isSet
        ? widget.accent.withValues(alpha: isDark ? 0.5 : 0.35)
        : (isDark ? AppColors.darkBorder : AppColors.border);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              widget.onTap();
            },
            onHighlightChanged: (v) => setState(() => _pressed = v),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            child: Ink(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                border: Border.all(color: border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: widget.accent.withValues(alpha: isDark ? 0.22 : 0.11),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(widget.icon, color: fg, size: 21),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.title, style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 2),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: Text(
                            widget.value,
                            key: ValueKey('${widget.title}-${widget.value}'),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: widget.isSet
                                      ? fg
                                      : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                                  fontWeight: widget.isSet ? FontWeight.w700 : FontWeight.w400,
                                ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurfaceMuted : AppColors.mintSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.isSet ? Icons.edit_outlined : Icons.chevron_right_rounded,
                      size: 16,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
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

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.name, required this.detail, this.onRemove});
  final String name;
  final String detail;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            onRemove == null ? Icons.contact_phone_outlined : Icons.person_rounded,
            color: isDark ? AppColors.darkPrimary : AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: Theme.of(context).textTheme.titleSmall),
              Text(detail, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        if (onRemove != null)
          IconButton(
            onPressed: onRemove,
            icon: Icon(
              Icons.close_rounded,
              size: 18,
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
            tooltip: 'Remove contact',
          ),
      ],
    );
  }
}
