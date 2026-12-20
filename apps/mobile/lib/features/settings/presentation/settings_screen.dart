import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_cards.dart';
import '../../../shared/providers/app_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final config = ref.watch(appConfigProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : Colors.white;
    final border = isDark ? AppColors.darkBorder : AppColors.border;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          SectionHeader(title: l10n.t('appearance')),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(AppSpacing.radiusLg), border: Border.all(color: border)),
            child: RadioGroup<ThemeMode>(
              groupValue: themeMode,
              onChanged: (v) {
                if (v != null) ref.read(themeModeProvider.notifier).setThemeMode(v);
              },
              child: Column(children: [
                RadioListTile<ThemeMode>(
                  value: ThemeMode.light,
                  title: Text(l10n.t('lightMode')),
                  secondary: Icon(Icons.light_mode_rounded, color: isDark ? AppColors.darkPrimary : AppColors.primary),
                  activeColor: isDark ? AppColors.darkPrimary : AppColors.primary,
                ),
                const Divider(height: 1),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.dark,
                  title: Text(l10n.t('darkMode')),
                  secondary: Icon(Icons.dark_mode_rounded, color: isDark ? AppColors.darkPrimary : AppColors.primary),
                  activeColor: isDark ? AppColors.darkPrimary : AppColors.primary,
                ),
                const Divider(height: 1),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.system,
                  title: Text(l10n.t('systemMode')),
                  secondary: Icon(Icons.brightness_auto_rounded, color: isDark ? AppColors.darkPrimary : AppColors.primary),
                  activeColor: isDark ? AppColors.darkPrimary : AppColors.primary,
                ),
              ]),
            ),
          ).animate().fadeIn(duration: 260.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
          const SizedBox(height: 20),
          SectionHeader(title: l10n.t('language')),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(AppSpacing.radiusLg), border: Border.all(color: border)),
            child: RadioGroup<String>(
              groupValue: locale.languageCode,
              onChanged: (v) {
                if (v != null) ref.read(localeProvider.notifier).setLocale(Locale(v));
              },
              child: const Column(children: [
                _LangTile(label: 'English', code: 'en'),
                Divider(height: 1),
                _LangTile(label: 'বাংলা (Bengali)', code: 'bn'),
                Divider(height: 1),
                _LangTile(label: 'हिन्दी (Hindi)', code: 'hi'),
              ]),
            ),
          ).animate(delay: 60.ms).fadeIn(duration: 260.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
          const SizedBox(height: 20),
          SectionHeader(title: l10n.t('privacy')),
          const SizedBox(height: 12),
          _SettingTile(icon: Icons.privacy_tip_outlined, title: l10n.t('privacy'), subtitle: 'How AidMate handles data (demo).', onTap: () => _showInfo(context, l10n.t('privacy'), 'This demo does not upload your personal data to a server. Sensitive health information should not be stored without clear consent and secure backend handling. Permissions are requested only when you use a feature.')),
          _SettingTile(icon: Icons.description_outlined, title: l10n.t('terms'), subtitle: 'Terms for using this prototype.', onTap: () => _showInfo(context, l10n.t('terms'), 'AidMate provides general first-aid information for guidance only. It is not medical advice, diagnosis, or treatment. In an emergency, contact local emergency services immediately.')),
          _SettingTile(icon: Icons.delete_outline_rounded, title: l10n.t('deleteAccount'), subtitle: 'Available when backend account support is connected.', onTap: () => _showInfo(context, l10n.t('deleteAccount'), 'Account/data deletion requires a connected backend account. In this local demo, you can sign out to clear the local demo session.')),
          const SizedBox(height: 20),
          const SectionHeader(title: 'About'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(AppSpacing.radiusLg), border: Border.all(color: border)),
            child: Column(children: [
              _AboutRow(label: l10n.t('version'), value: '1.0.0+1 (demo)'),
              const SizedBox(height: 8),
              _AboutRow(label: 'Environment', value: config.useMockApi ? 'Development / Mock API' : config.environment.name),
              const SizedBox(height: 8),
              _AboutRow(label: 'Backend', value: config.useMockApi ? 'Not connected (local mock)' : config.apiBaseUrl),
            ]),
          ),
          const SizedBox(height: 16),
          const InfoBanner(message: 'AidMate is an information and guidance interface. It does not replace emergency services or professional medical care.'),
        ],
      ),
    );
  }

  void _showInfo(BuildContext context, String title, String body) {
    showDialog<void>(context: context, builder: (context) => AlertDialog(title: Text(title), content: Text(body), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))]));
  }
}

class _LangTile extends StatelessWidget {
  const _LangTile({required this.label, required this.code});
  final String label;
  final String code;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return RadioListTile<String>(value: code, title: Text(label), activeColor: isDark ? AppColors.darkPrimary : AppColors.primary);
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Ink(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
          ),
          child: Row(children: [
            Icon(icon, color: isDark ? AppColors.darkPrimary : AppColors.primary),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.titleSmall), const SizedBox(height: 2), Text(subtitle, style: Theme.of(context).textTheme.bodySmall)])),
            Icon(Icons.chevron_right_rounded, color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
          ]),
        ),
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(children: [Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)), Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary, fontWeight: FontWeight.w600))]);
  }
}
