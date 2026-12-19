import 'package:cupertino_ui/cupertino_ui.dart';

/// Shared motion + layout tokens so every animation in the app
/// speaks the same language: short (150–350ms), calm, and quiet —
/// no celebration effects, matching the product's non-gamified
/// identity. All durations collapse to zero when the platform asks
/// for reduced motion ([MediaQueryData.disableAnimations], driven
/// by iOS Reduce Motion / Windows animation settings).
abstract final class AppMotion {
  /// Press feedback, hover washes, small state flips.
  static const Duration fast = Duration(milliseconds: 150);

  /// Default state transitions: check-in, selection, crossfades.
  static const Duration standard = Duration(milliseconds: 240);

  /// Larger moves: pane changes, calendar month, tab-bar morph.
  static const Duration gentle = Duration(milliseconds: 340);

  /// Entering elements decelerate into place.
  static const Curve enter = Curves.easeOutCubic;

  /// Leaving elements accelerate away.
  static const Curve exit = Curves.easeInCubic;

  /// Two-way state changes (fill, ring, thumb movement).
  static const Curve standardCurve = Curves.easeInOutCubic;

  /// Mild overshoot for the check mark / press release. Kept small
  /// on purpose — a settle, not a bounce.
  static const Curve spring = Cubic(0.34, 1.25, 0.64, 1);

  /// Whether the user asked the platform to minimize animation.
  static bool reducedMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// [duration], or zero under reduced motion so state changes
  /// still apply instantly instead of being skipped.
  static Duration duration(BuildContext context, Duration duration) =>
      reducedMotion(context) ? Duration.zero : duration;
}

/// Spacing scale (4pt grid) for new/edited layout code.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Corner radii, concentric with the grouped-list look: content
/// groups stay at the iOS 10pt, chrome/dialogs get larger radii,
/// pills are fully round.
abstract final class AppRadius {
  static const double group = 10;
  static const double card = 14;
  static const double dialog = 20;
  static const double sidebar = 24;
  static const double pill = 999;
}

/// Soft elevation for lifted elements (drag proxy, dialogs).
/// Content stays flat; shadows belong to things above content.
abstract final class AppShadows {
  static List<BoxShadow> lifted(BuildContext context) {
    final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    return [
      BoxShadow(
        color: CupertinoColors.black.withValues(alpha: dark ? 0.4 : 0.16),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
    ];
  }
}

/// One-shot entrance: fades in while rising a few points. Used for
/// empty states and first-appearing content; plays once per mount
/// and is instant under reduced motion.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({super.key, required this.child, this.offsetY = 10});

  final Widget child;

  /// Starting vertical offset in logical pixels.
  final double offsetY;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.gentle,
  );
  late final Animation<double> _curved = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.enter,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reducedMotion(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curved,
      builder: (context, child) => Opacity(
        opacity: _curved.value,
        child: Transform.translate(
          offset: Offset(0, widget.offsetY * (1 - _curved.value)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// Crossfade + slight slide between two states keyed by the
/// child's key (segment switch, detail-pane selection, calendar
/// month). [direction] > 0 slides the new child in from the right
/// (forward), < 0 from the left; 0 is a plain crossfade with a
/// small rise. Outgoing and incoming overlap so layout never jumps.
class CrossfadeSlide extends StatelessWidget {
  const CrossfadeSlide({
    super.key,
    required this.child,
    this.direction = 0,
    this.duration = AppMotion.standard,
  });

  final Widget child;
  final int direction;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.duration(context, duration),
      switchInCurve: AppMotion.enter,
      switchOutCurve: AppMotion.exit,
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: Alignment.topCenter,
        children: [...previousChildren, ?currentChild],
      ),
      transitionBuilder: (child, animation) {
        final begin = direction == 0
            ? const Offset(0, 0.015)
            : Offset(0.04 * direction, 0);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: begin,
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// A number that rolls vertically when it changes: up on increase,
/// down on decrease (check-in counts). Width stays stable via
/// tabular figures so rows do not jitter.
class RollingNumber extends StatefulWidget {
  const RollingNumber({
    super.key,
    required this.value,
    required this.style,
    this.suffix = '',
  });

  final int value;
  final TextStyle style;

  /// Static text after the number, e.g. " / 3".
  final String suffix;

  @override
  State<RollingNumber> createState() => _RollingNumberState();
}

class _RollingNumberState extends State<RollingNumber> {
  int _direction = 1;

  @override
  void didUpdateWidget(RollingNumber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _direction = widget.value > oldWidget.value ? 1 : -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSwitcher(
          duration: AppMotion.duration(context, AppMotion.standard),
          switchInCurve: AppMotion.enter,
          switchOutCurve: AppMotion.exit,
          transitionBuilder: (child, animation) {
            final isNew = child.key == ValueKey(widget.value);
            final beginY = isNew ? 0.55 * _direction : -0.55 * _direction;
            return ClipRect(
              child: FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: Offset(0, beginY),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
            );
          },
          child: Text(
            '${widget.value}',
            key: ValueKey(widget.value),
            style: style,
          ),
        ),
        if (widget.suffix.isNotEmpty) Text(widget.suffix, style: style),
      ],
    );
  }
}

/// An [Icon] whose color crossfades when selection state changes
/// (tab bar, sidebar), instead of snapping.
class AnimatedIconColor extends StatelessWidget {
  const AnimatedIconColor({
    super.key,
    required this.icon,
    required this.color,
    required this.size,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: color),
      duration: AppMotion.duration(context, AppMotion.standard),
      curve: AppMotion.standardCurve,
      builder: (context, animated, _) =>
          Icon(icon, size: size, color: animated),
    );
  }
}

/// Counts toward [value] whenever it changes (statistics), e.g.
/// after a check-in. Mounting shows the value as-is; reduced
/// motion always shows the final value immediately.
class CountUpText extends StatelessWidget {
  const CountUpText({
    super.key,
    required this.value,
    required this.format,
    this.style,
  });

  final double value;
  final String Function(double value) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = (style ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    if (AppMotion.reducedMotion(context)) {
      return Text(format(value), style: effectiveStyle);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value),
      duration: AppMotion.gentle,
      curve: AppMotion.enter,
      builder: (context, animated, _) =>
          Text(format(animated), style: effectiveStyle),
    );
  }
}
