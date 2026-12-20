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
import '../../../core/widgets/app_cards.dart';
import '../../../shared/providers/app_providers.dart';
import '../domain/chat_message.dart';

class _PromptCardData {
  const _PromptCardData({
    required this.prompt,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.isUrgent = false,
  });

  final String prompt;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isUrgent;
}

const _promptCards = <_PromptCardData>[
  _PromptCardData(
    prompt: 'Chest pain',
    subtitle: 'Urgent heart alert',
    icon: Icons.monitor_heart_rounded,
    color: Color(0xFFBE123C),
    isUrgent: true,
  ),
  _PromptCardData(
    prompt: 'Someone is bleeding',
    subtitle: 'Injury demo guide',
    icon: Icons.water_drop_rounded,
    color: Color(0xFFE11D48),
    isUrgent: true,
  ),
  _PromptCardData(
    prompt: 'Choking help',
    subtitle: 'Breathing distress',
    icon: Icons.air_rounded,
    color: Color(0xFF2563EB),
    isUrgent: true,
  ),
  _PromptCardData(
    prompt: 'Snake bite',
    subtitle: 'Bite & sting alert',
    icon: Icons.pest_control_rounded,
    color: Color(0xFF7C3AED),
    isUrgent: true,
  ),
  _PromptCardData(
    prompt: 'Burn injury',
    subtitle: 'Heat or fire burn',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFD97706),
  ),
  _PromptCardData(
    prompt: 'Nearest hospital',
    subtitle: 'Open Maps finder',
    icon: Icons.local_hospital_rounded,
    color: Color(0xFF1D4ED8),
  ),
  _PromptCardData(
    prompt: 'Blood test lab',
    subtitle: 'Find diagnostic lab',
    icon: Icons.biotech_rounded,
    color: Color(0xFF0F766E),
  ),
  _PromptCardData(
    prompt: 'Fainting',
    subtitle: 'Sudden dizziness',
    icon: Icons.healing_rounded,
    color: Color(0xFF059669),
  ),
];

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});
  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  bool _hasFocus = false;
  bool _disclaimerExpanded = false;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) setState(() => _hasFocus = _focusNode.hasFocus);
    });
    _controller.addListener(() {
      final has = _controller.text.trim().isNotEmpty;
      if (has != _hasText && mounted) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    HapticFeedback.selectionClick();
    _controller.clear();
    FocusScope.of(context).unfocus();
    final future = ref.read(assistantControllerProvider.notifier).ask(trimmed);
    _scrollToEnd();
    await future;
    if (mounted) _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 180,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _callEmergency() async {
    try {
      final ok = await launchUrl(
        Uri(scheme: 'tel', path: AppConstants.emergencyNumber),
        mode: LaunchMode.externalApplication,
      );
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the phone dialer on this device.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the phone dialer on this device.')),
        );
      }
    }
  }

  void _confirmClear() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear conversation?'),
        content: const Text('This removes all messages in the current assistant chat.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              ref.read(assistantControllerProvider.notifier).clear();
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(assistantControllerProvider);
    final isDemo = ref.watch(appConfigProvider).useMockApi;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isInitial = state.messages.length <= 1 && !state.isSending;
    final canClear = state.messages.length > 1;
    final surface = isDark ? AppColors.darkSurface : Colors.white;
    final border = isDark ? AppColors.darkBorder : AppColors.border;
    final primaryAccent = isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0F766E);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            // Custom AI Assistant Header
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.md, AppSpacing.xs),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0D9488), Color(0xFF059669)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: const [
                        BoxShadow(color: Color(0x2E0D9488), blurRadius: 10, offset: Offset(0, 4)),
                      ],
                    ),
                    child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                l10n.t('assistantTitle'),
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isDemo) ...[
                              const SizedBox(width: 8),
                              const DemoPill(label: 'Demo'),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0D9488),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                isDemo ? 'Local demo • Not medical advice' : 'Online • Safety guidance',
                                style: Theme.of(context).textTheme.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Compact 112 quick-call button
                  Material(
                    color: isDark ? AppColors.darkEmergencySoft : AppColors.emergencySoft,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: _callEmergency,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.emergency.withValues(alpha: isDark ? 0.45 : 0.28),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.call_rounded,
                              size: 14,
                              color: isDark ? AppColors.darkEmergency : AppColors.emergency,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '112',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: isDark ? AppColors.darkEmergency : AppColors.emergency,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (canClear) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: state.isSending ? null : _confirmClear,
                      icon: const Icon(Icons.delete_sweep_outlined),
                      tooltip: 'Clear chat',
                    ),
                  ],
                ],
              ),
            ),

            // Compact Collapsible Safety Notice Strip
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 6, AppSpacing.lg, 0),
              child: _CollapsibleSafetyBanner(
                expanded: _disclaimerExpanded,
                disclaimer: l10n.t('aiDisclaimer'),
                emergencyNote: l10n.t('contactEmergency'),
                onToggle: () {
                  HapticFeedback.selectionClick();
                  setState(() => _disclaimerExpanded = !_disclaimerExpanded);
                },
              ),
            ),

            // Main Chat / Welcome Hero Body
            Expanded(
              child: isInitial
                  ? ListView(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
                      children: [
                        _WelcomeHeroCard(
                          greetingText: state.messages.first.text,
                          isDark: isDark,
                        ).animate().fadeIn(duration: 280.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Icon(Icons.bolt_rounded, size: 18, color: primaryAccent),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Quick topics to ask',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _promptCards.length,
                          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 220,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            mainAxisExtent: 76 + (MediaQuery.textScalerOf(context).scale(1.0) * 26),
                          ),
                          itemBuilder: (context, index) {
                            final card = _promptCards[index];
                            return _QuickPromptCard(
                              data: card,
                              onTap: () => _send(card.prompt),
                            )
                                .animate(delay: (index * 30).ms)
                                .fadeIn(duration: 240.ms)
                                .slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic);
                          },
                        ),
                      ],
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
                      itemCount: state.messages.length + (state.isSending ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (state.isSending && index == state.messages.length) {
                          return const _TypingBubble();
                        }
                        final m = state.messages[index];
                        return _MessageBubble(
                          message: m,
                          onRetry: m.isError && m.failedPrompt != null ? () => _send(m.failedPrompt!) : null,
                          onCallEmergency: _callEmergency,
                          onOpenGuide: m.relatedGuideId == null
                              ? null
                              : () => context.push('/first-aid/${m.relatedGuideId}'),
                          onOpenHospitals: m.suggestHospital ? () => context.push(Routes.hospitals) : null,
                          onOpenLabs: m.suggestLab ? () => context.push(Routes.labs) : null,
                          onCopy: () {
                            Clipboard.setData(ClipboardData(text: m.text));
                            HapticFeedback.selectionClick();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Response copied.'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),

            // Compact Follow-up Suggestion Chips while actively chatting
            if (!isInitial)
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
                  itemCount: _promptCards.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final item = _promptCards[i];
                    final fg = isDark ? Color.lerp(item.color, Colors.white, 0.28)! : item.color;
                    return Material(
                      color: isDark
                          ? Color.alphaBlend(item.color.withValues(alpha: 0.14), AppColors.darkSurface)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        onTap: state.isSending ? null : () => _send(item.prompt),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: item.color.withValues(alpha: isDark ? 0.36 : 0.25),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(item.icon, size: 14, color: fg),
                              const SizedBox(width: 5),
                              Text(
                                item.prompt,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

            // Floating Modern Composer Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 6, AppSpacing.md, AppSpacing.md),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.fromLTRB(6, 5, 6, 5),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: _hasFocus
                        ? primaryAccent.withValues(alpha: isDark ? 0.75 : 0.65)
                        : border,
                    width: _hasFocus ? 1.5 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _hasFocus
                          ? primaryAccent.withValues(alpha: isDark ? 0.2 : 0.14)
                          : (isDark ? AppColors.darkShadow : AppColors.shadow),
                      blurRadius: _hasFocus ? 16 : 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    IconButton(
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Voice input is coming soon.')),
                      ),
                      icon: Icon(Icons.mic_none_rounded, color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                      tooltip: 'Voice input (coming soon)',
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: TextField(
                          controller: _controller,
                          focusNode: _focusNode,
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          onSubmitted: _send,
                          decoration: InputDecoration(
                            hintText: l10n.t('typeMessage'),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    AnimatedScale(
                      scale: _hasText ? 1.0 : 0.94,
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutBack,
                      child: SizedBox(
                        height: 44,
                        width: 44,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: state.isSending
                                  ? [Colors.grey.shade400, Colors.grey.shade500]
                                  : [
                                      isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0D9488),
                                      isDark ? AppColors.darkPrimary : AppColors.primary,
                                    ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: state.isSending
                                ? const []
                                : [
                                    BoxShadow(
                                      color: primaryAccent.withValues(alpha: 0.32),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                          ),
                          child: IconButton(
                            onPressed: state.isSending ? null : () => _send(_controller.text),
                            color: isDark ? const Color(0xFF04221B) : Colors.white,
                            icon: const Icon(Icons.send_rounded, size: 19),
                            tooltip: 'Send message',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CollapsibleSafetyBanner extends StatelessWidget {
  const _CollapsibleSafetyBanner({
    required this.expanded,
    required this.disclaimer,
    required this.emergencyNote,
    required this.onToggle,
  });

  final bool expanded;
  final String disclaimer;
  final String emergencyNote;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF2B2113) : const Color(0xFFFFF8EC);
    final border = isDark ? const Color(0xFF5A4220) : const Color(0xFFF4D7B5);
    final fg = isDark ? const Color(0xFFF5C16C) : const Color(0xFF9A5A00);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.shield_outlined, size: 16, color: fg),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Demo guidance only — not medical advice',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w700,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 220),
                    child: Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: fg),
                  ),
                ],
              ),
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 220),
                sizeCurve: Curves.easeOutCubic,
                crossFadeState: expanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                firstChild: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 120),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          disclaimer,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          emergencyNote,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: isDark ? AppColors.darkEmergency : AppColors.emergency,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                secondChild: const SizedBox(width: double.infinity, height: 0),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeHeroCard extends StatelessWidget {
  const _WelcomeHeroCard({required this.greetingText, required this.isDark});
  final String greetingText;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF103E3A), Color(0xFF143126)]
              : const [Color(0xFFE6FFFA), Color(0xFFFFFFFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF235C55) : const Color(0xFF99F6E4),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? AppColors.darkShadow : const Color(0x140D9488),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0D9488), Color(0xFF1F8F5F)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.support_agent_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How can I help you right now?',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Describe symptoms, ask for a hospital, or find a lab.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurface.withValues(alpha: 0.72)
                  : Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : const Color(0xFFCCFBF1),
              ),
            ),
            child: Text(
              greetingText,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    height: 1.4,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickPromptCard extends StatefulWidget {
  const _QuickPromptCard({required this.data, required this.onTap});
  final _PromptCardData data;
  final VoidCallback onTap;

  @override
  State<_QuickPromptCard> createState() => _QuickPromptCardState();
}

class _QuickPromptCardState extends State<_QuickPromptCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? Color.lerp(data.color, Colors.white, 0.3)! : data.color;
    final bg = isDark
        ? Color.alphaBlend(data.color.withValues(alpha: 0.14), AppColors.darkSurface)
        : Colors.white;
    final border = isDark ? data.color.withValues(alpha: 0.34) : data.color.withValues(alpha: 0.22);

    return AnimatedScale(
      scale: _pressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (v) => setState(() => _pressed = v),
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: border),
              boxShadow: [
                BoxShadow(
                  color: isDark ? AppColors.darkShadow : data.color.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: data.color.withValues(alpha: isDark ? 0.24 : 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(data.icon, color: fg, size: 19),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              data.prompt,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (data.isUrgent)
                            Container(
                              width: 7,
                              height: 7,
                              margin: const EdgeInsets.only(left: 4),
                              decoration: const BoxDecoration(
                                color: AppColors.emergency,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        data.subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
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
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    this.onRetry,
    required this.onCallEmergency,
    this.onOpenGuide,
    this.onOpenHospitals,
    this.onOpenLabs,
    required this.onCopy,
  });

  final ChatMessage message;
  final VoidCallback? onRetry;
  final VoidCallback onCallEmergency;
  final VoidCallback? onOpenGuide;
  final VoidCallback? onOpenHospitals;
  final VoidCallback? onOpenLabs;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == ChatRole.user;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrgent = !isUser && message.urgency == AiUrgency.urgent;
    final borderColor = isUrgent
        ? (isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFCA5A5))
        : (isDark ? AppColors.darkBorder : AppColors.border);

    final bubble = Container(
      constraints: const BoxConstraints(maxWidth: 520),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: isUser
            ? const LinearGradient(
                colors: [Color(0xFF1F8F5F), Color(0xFF0E5C3B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : (isUrgent
                ? LinearGradient(
                    colors: isDark
                        ? const [Color(0xFF33181B), Color(0xFF211417)]
                        : const [Color(0xFFFFF1F2), Color(0xFFFFFFFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null),
        color: isUser || isUrgent
            ? null
            : (isDark ? AppColors.darkSurface : Colors.white),
        borderRadius: BorderRadius.circular(20).copyWith(
          bottomRight: isUser ? const Radius.circular(6) : null,
          bottomLeft: isUser ? null : const Radius.circular(6),
        ),
        border: isUser ? null : Border.all(color: borderColor, width: isUrgent ? 1.4 : 1),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? AppColors.darkShadow
                : (isUrgent ? const Color(0x18D92D20) : const Color(0x0E0B2E20)),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser && (message.isDemo || isUrgent)) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (message.isDemo) const DemoPill(label: 'Demo response'),
                if (isUrgent)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkEmergencySoft : AppColors.emergencySoft,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFCA5A5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.emergency_rounded,
                          size: 13,
                          color: isDark ? AppColors.darkEmergency : AppColors.emergency,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Urgent',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: isDark ? AppColors.darkEmergency : AppColors.emergency,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Text(
            message.text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isUser
                      ? Colors.white
                      : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
                  height: 1.42,
                ),
          ),
          if (!isUser && (isUrgent || onOpenGuide != null || onOpenHospitals != null || onOpenLabs != null)) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (isUrgent)
                  _ReplyActionChip(
                    icon: Icons.call_rounded,
                    label: 'Call 112 (India)',
                    color: isDark ? AppColors.darkEmergency : AppColors.emergency,
                    onTap: onCallEmergency,
                  ),
                if (onOpenGuide != null)
                  _ReplyActionChip(
                    icon: Icons.menu_book_rounded,
                    label: message.relatedGuideTitle != null
                        ? 'Open ${message.relatedGuideTitle} guide'
                        : 'Open guide',
                    color: isDark ? AppColors.darkPrimary : AppColors.primaryDark,
                    onTap: onOpenGuide!,
                  ),
                if (onOpenHospitals != null)
                  _ReplyActionChip(
                    icon: Icons.local_hospital_rounded,
                    label: 'Nearest hospital',
                    color: isDark ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8),
                    onTap: onOpenHospitals!,
                  ),
                if (onOpenLabs != null)
                  _ReplyActionChip(
                    icon: Icons.biotech_rounded,
                    label: 'Diagnostic labs',
                    color: isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0F766E),
                    onTap: onOpenLabs!,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                TimeOfDay.fromDateTime(message.timestamp).format(context),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isUser
                          ? Colors.white70
                          : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                      fontSize: 11,
                    ),
              ),
              if (!isUser && !message.isError) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: onCopy,
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Icon(
                      Icons.copy_rounded,
                      size: 14,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
              if (onRetry != null) ...[
                const SizedBox(width: 8),
                TextButton(onPressed: onRetry, child: const Text('Retry')),
              ],
            ],
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              width: 30,
              height: 30,
              margin: const EdgeInsets.only(right: 8, bottom: 2),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isUrgent
                      ? const [Color(0xFFEF4444), Color(0xFFB91C1C)]
                      : const [Color(0xFF0D9488), Color(0xFF059669)],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isUrgent ? Icons.emergency_rounded : Icons.auto_awesome_rounded,
                size: 15,
                color: Colors.white,
              ),
            ),
          ],
          Flexible(child: bubble),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 240.ms)
        .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic)
        .scale(begin: const Offset(0.97, 0.97), end: const Offset(1, 1), curve: Curves.easeOutCubic);
  }
}

class _ReplyActionChip extends StatelessWidget {
  const _ReplyActionChip({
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
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: color.withValues(alpha: isDark ? 0.18 : 0.1),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: color.withValues(alpha: isDark ? 0.42 : 0.28)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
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

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 30,
            height: 30,
            margin: const EdgeInsets.only(right: 8, bottom: 2),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF0D9488), Color(0xFF059669)]),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome_rounded, size: 15, color: Colors.white),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : Colors.white,
              borderRadius: BorderRadius.circular(18).copyWith(bottomLeft: const Radius.circular(6)),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0D9488),
                  ),
                ),
                const SizedBox(width: 10),
                Text('Preparing a response...', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 200.ms);
  }
}
