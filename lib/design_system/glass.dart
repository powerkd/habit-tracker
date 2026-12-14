import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';

/// Restrained iOS 26-style glass, applied only to chrome: the tab
/// bar, navigation-bar actions, and primary buttons. Content areas
/// (grouped lists, cards, forms, calendar) stay opaque as before.
///
/// Each glass surface is one [BackdropFilter]; keep their count low
/// (tab bar + a couple of nav buttons per screen) for performance.

/// Bottom clearance content needs so the floating tab bar never
/// obscures the end of a scroll view. Content still scrolls under
/// the bar; this is trailing padding, not a layout inset.
const double kGlassTabBarClearance = 104;

/// Translucent blurred surface with a hairline highlight border,
/// the core of the glass look. [tint] mixes an accent wash into the
/// surface for prominent actions.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(999)),
    this.tint,
    this.tintStrength = 0.28,
    this.blurSigma = 18,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final Color? tint;
  final double tintStrength;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.brightnessOf(context);
    final dark = brightness == Brightness.dark;
    final base = CupertinoColors.systemBackground.resolveFrom(context);
    var surface = base.withValues(alpha: dark ? 0.42 : 0.55);
    if (tint != null) {
      surface = Color.alphaBlend(
        tint!.withValues(alpha: tintStrength),
        surface,
      );
    }
    final highlight = CupertinoColors.white.withValues(
      alpha: dark ? 0.22 : 0.55,
    );
    return ClipRSuperellipse(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: surface,
            shape: RoundedSuperellipseBorder(
              borderRadius: borderRadius,
              side: BorderSide(color: highlight, width: 0.8),
            ),
            shadows: [
              BoxShadow(
                color: CupertinoColors.black.withValues(
                  alpha: dark ? 0.35 : 0.12,
                ),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Shared press feedback: slight shrink + dim while touched, like
/// iOS glass controls. Disabled when [onPressed] is null.
class _GlassPressable extends StatefulWidget {
  const _GlassPressable({
    required this.onPressed,
    required this.child,
    this.semanticLabel,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final String? semanticLabel;

  @override
  State<_GlassPressable> createState() => _GlassPressableState();
}

class _GlassPressableState extends State<_GlassPressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _pressed ? 0.94 : 1,
          duration: const Duration(milliseconds: 120),
          child: AnimatedOpacity(
            opacity: !enabled
                ? 0.45
                : _pressed
                ? 0.75
                : 1,
            duration: const Duration(milliseconds: 120),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Circular glass icon button for nav-bar actions (add, back).
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.size = 38,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoTheme.of(context).primaryColor;
    return _GlassPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      child: GlassSurface(
        child: SizedBox.square(
          dimension: size,
          child: Icon(icon, size: 20, color: accent),
        ),
      ),
    );
  }
}

/// Pill glass text button for nav-bar actions (Edit, Done, Cancel,
/// Save). [prominent] tints the glass with the accent color and
/// semibolds the label, for the primary action of a screen.
class GlassPillButton extends StatelessWidget {
  const GlassPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.prominent = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoTheme.of(context).primaryColor;
    return _GlassPressable(
      onPressed: onPressed,
      child: GlassSurface(
        tint: prominent ? accent : null,
        tintStrength: 0.32,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Text(
            label,
            style: TextStyle(
              color: accent,
              fontSize: 16,
              fontWeight: prominent ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

/// Translucent background for Cupertino navigation bars so content
/// scrolls under them with a frosted tint. (The sliver nav bar has
/// no backdrop-blur hook; the glass buttons carry the effect.)
Color glassNavBarBackground(BuildContext context) {
  final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
  return CupertinoColors.systemBackground
      .resolveFrom(context)
      .withValues(alpha: dark ? 0.55 : 0.65);
}
