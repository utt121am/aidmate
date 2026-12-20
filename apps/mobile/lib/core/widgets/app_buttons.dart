import 'package:flutter/material.dart';
import '../theme/app_spacing.dart';

class AidMatePrimaryButton extends StatefulWidget {
  const AidMatePrimaryButton({super.key, required this.label, this.onPressed, this.icon, this.isLoading = false});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  @override
  State<AidMatePrimaryButton> createState() => _AidMatePrimaryButtonState();
}

class _AidMatePrimaryButtonState extends State<AidMatePrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = !widget.isLoading && widget.onPressed != null;
    return AnimatedScale(
      scale: _pressed && enabled ? 0.975 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Listener(
        onPointerDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onPointerUp: (_) {
          if (_pressed) setState(() => _pressed = false);
        },
        onPointerCancel: (_) {
          if (_pressed) setState(() => _pressed = false);
        },
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: widget.isLoading ? null : widget.onPressed,
            icon: widget.isLoading
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Icon(widget.icon ?? Icons.arrow_forward_rounded, size: 18),
            label: Text(widget.label),
          ),
        ),
      ),
    );
  }
}

class AidMateSecondaryButton extends StatefulWidget {
  const AidMateSecondaryButton({super.key, required this.label, this.onPressed, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  State<AidMateSecondaryButton> createState() => _AidMateSecondaryButtonState();
}

class _AidMateSecondaryButtonState extends State<AidMateSecondaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return AnimatedScale(
      scale: _pressed && enabled ? 0.975 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Listener(
        onPointerDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onPointerUp: (_) {
          if (_pressed) setState(() => _pressed = false);
        },
        onPointerCancel: (_) {
          if (_pressed) setState(() => _pressed = false);
        },
        child: SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: widget.onPressed,
            icon: Icon(widget.icon ?? Icons.info_outline_rounded, size: 18),
            label: Text(widget.label),
          ),
        ),
      ),
    );
  }
}

class EmergencySosButton extends StatefulWidget {
  const EmergencySosButton({super.key, required this.label, required this.onPressed, this.compact = false});
  final String label;
  final VoidCallback onPressed;
  final bool compact;

  @override
  State<EmergencySosButton> createState() => _EmergencySosButtonState();
}

class _EmergencySosButtonState extends State<EmergencySosButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Ink(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFEF4444), Color(0xFFCB1E1E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          child: InkWell(
            onTap: widget.onPressed,
            onHighlightChanged: (value) => setState(() => _pressed = value),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            splashColor: Colors.white.withValues(alpha: 0.2),
            highlightColor: Colors.black.withValues(alpha: 0.06),
            child: Container(
              constraints: BoxConstraints(minHeight: widget.compact ? 52 : 60),
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: widget.compact ? 14 : 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.sos_rounded, size: 22, color: Colors.white),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      widget.label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.white),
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

class GoogleSignInButton extends StatefulWidget {
  const GoogleSignInButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  State<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends State<GoogleSignInButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final enabled = widget.onPressed != null;
    final bg = isDark ? const Color(0xFF1B3A2E) : Colors.white;
    final border = isDark ? const Color(0xFF336652) : const Color(0xFFDADCE0);
    final fg = isDark ? const Color(0xFFEDF8F2) : const Color(0xFF1F1F1F);

    return AnimatedScale(
      scale: _pressed && enabled ? 0.975 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: InkWell(
          onTap: widget.onPressed,
          onHighlightChanged: enabled ? (v) => setState(() => _pressed = v) : null,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CustomPaint(painter: _GoogleLogoPainter()),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    widget.label,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w600,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2 * s
      ..strokeCap = StrokeCap.butt;

    final rect = Rect.fromLTWH(2.8 * s, 2.8 * s, 18.4 * s, 18.4 * s);
    // Blue right arc
    stroke.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.35, 1.15, false, stroke);
    // Green bottom arc
    stroke.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.8, 1.55, false, stroke);
    // Yellow left-bottom arc
    stroke.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.35, 1.55, false, stroke);
    // Red top arc
    stroke.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, 3.9, 1.65, false, stroke);

    // Blue horizontal bar
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(12 * s, 9.9 * s, 10.2 * s, 4.2 * s), barPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
