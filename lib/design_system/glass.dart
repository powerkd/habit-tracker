import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/app_theme.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/design_system/text_styles.dart';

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
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadius.pill)),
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
    // Isolate the blur repaint from scrolling content beneath.
    return RepaintBoundary(
      child: ClipRSuperellipse(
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
      ),
    );
  }
}

/// Shared press feedback: iOS 26 interactive glass — the control
/// scales up slightly and brightens while touched, then springs
/// back on release. Disabled when [onPressed] is null.
class _GlassPressable extends StatefulWidget {
  const _GlassPressable({
    required this.onPressed,
    required this.child,
    this.semanticLabel,
    this.dimmed = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final String? semanticLabel;

  /// Visually dimmed like a disabled button but still tappable,
  /// so tapping can explain why the action is not ready yet.
  final bool dimmed;

  @override
  State<_GlassPressable> createState() => _GlassPressableState();
}

class _GlassPressableState extends State<_GlassPressable> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: enabled ? (_) => setState(() => _hovered = true) : null,
        onExit: enabled ? (_) => setState(() => _hovered = false) : null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTap: widget.onPressed,
          child: AnimatedScale(
            scale: _pressed ? 1.07 : (_hovered ? 1.03 : 1),
            duration: AppMotion.duration(
              context,
              _pressed ? AppMotion.fast : AppMotion.gentle,
            ),
            curve: _pressed ? AppMotion.enter : AppMotion.spring,
            child: AnimatedOpacity(
              opacity: enabled && !widget.dimmed ? 1 : 0.45,
              duration: AppMotion.duration(context, AppMotion.fast),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  widget.child,
                  // Brightening wash while pressed. All glass buttons
                  // are pills/circles, so a pill clip matches them.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedContainer(
                        duration: AppMotion.duration(context, AppMotion.fast),
                        decoration: ShapeDecoration(
                          color: CupertinoColors.white.withValues(
                            alpha: _pressed ? 0.22 : (_hovered ? 0.1 : 0),
                          ),
                          shape: const RoundedSuperellipseBorder(
                            borderRadius: BorderRadius.all(
                              Radius.circular(AppRadius.pill),
                            ),
                          ),
                        ),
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
    final accent = AppTheme.accentTextColor(context);
    return _GlassPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      // Hit area at least 44pt; the glass circle keeps [size].
      child: SizedBox.square(
        dimension: size < 44 ? 44 : size,
        child: Center(
          child: GlassSurface(
            child: SizedBox.square(
              dimension: size,
              child: Icon(icon, size: 20, color: accent),
            ),
          ),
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
    this.dimmed = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool prominent;

  /// Dimmed but tappable (see _GlassPressable.dimmed).
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoTheme.of(context).primaryColor;
    return _GlassPressable(
      onPressed: onPressed,
      dimmed: dimmed,
      child: GlassSurface(
        tint: prominent ? accent : null,
        tintStrength: 0.32,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.button.copyWith(
                  color: AppTheme.accentTextColor(context),
                  fontWeight: prominent ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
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
/// Opacity is high (0.8 light / 0.75 dark) so sharp text scrolling
/// under the bar does not fight the large title — the tint reads
/// as the same glass family as the blurred chrome (audit M3b).
Color glassNavBarBackground(BuildContext context) {
  final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
  return CupertinoColors.systemBackground
      .resolveFrom(context)
      .withValues(alpha: dark ? 0.75 : 0.8);
}

/// Soft scroll edge: a gradient of the page background fading to
/// transparent, laid over content where it scrolls under chrome
/// (nav bar at the top, tab bar at the bottom) so the cut is a
/// fade instead of a hard line, like the iOS 26 scroll edge
/// effect. Gradient only (no extra backdrop blur) for performance.
class GlassScrollEdge extends StatelessWidget {
  const GlassScrollEdge({super.key, required this.edge, this.height = 96});

  /// Which screen edge the fade hugs.
  final VerticalDirection edge;
  final double height;

  @override
  Widget build(BuildContext context) {
    final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final base = CupertinoColors.systemBackground.resolveFrom(context);
    final strong = base.withValues(alpha: dark ? 0.85 : 0.9);
    final top = edge == VerticalDirection.up;
    return IgnorePointer(
      child: SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: top ? Alignment.topCenter : Alignment.bottomCenter,
              end: top ? Alignment.bottomCenter : Alignment.topCenter,
              colors: [strong, base.withValues(alpha: 0)],
              stops: const [0, 1],
            ),
          ),
        ),
      ),
    );
  }
}
