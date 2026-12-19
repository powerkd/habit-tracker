import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/motion.dart';

/// Mouse hover tracking for desktop rows and buttons. Touch
/// devices never trigger it, so mobile appearance is unchanged.
class HoverRegion extends StatefulWidget {
  const HoverRegion({super.key, required this.builder, this.cursor});

  final Widget Function(BuildContext context, bool hovered) builder;

  /// Pointer shown while hovering; defaults to the click cursor
  /// for tappable rows.
  final MouseCursor? cursor;

  @override
  State<HoverRegion> createState() => _HoverRegionState();
}

class _HoverRegionState extends State<HoverRegion> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.cursor ?? SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: widget.builder(context, _hovered),
    );
  }
}

/// Background for a list row in its resting / hovered / selected
/// states, shared by habit rows and settings rows. Returns null
/// for the resting state so the grouped-list default shows.
/// [tint] adds a very quiet wash (e.g. a completed habit's color)
/// below hover/selection in priority.
Color? rowBackgroundColor(
  BuildContext context, {
  required bool hovered,
  bool selected = false,
  Color? tint,
}) {
  final accent = CupertinoTheme.of(context).primaryColor;
  if (selected) return accent.withValues(alpha: 0.14);
  if (hovered) {
    final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    return CupertinoColors.systemGrey
        .resolveFrom(context)
        .withValues(alpha: dark ? 0.22 : 0.12);
  }
  if (tint != null) return tint.withValues(alpha: 0.07);
  return null;
}

/// Animates a list row's background between resting / hover /
/// selected / completed states instead of snapping, and draws the
/// keyboard-focus ring (arrow-key selection on desktop) as an
/// inset accent border. The tile inside must use a transparent
/// background so this layer shows through; the grouped section
/// clips the corners.
class AnimatedRowBackground extends StatelessWidget {
  const AnimatedRowBackground({
    super.key,
    required this.color,
    required this.child,
    this.focusRing = false,
  });

  final Color? color;
  final Widget child;

  /// Visible ring for keyboard navigation selection.
  final bool focusRing;

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoTheme.of(context).primaryColor;
    return AnimatedContainer(
      duration: AppMotion.duration(context, AppMotion.fast),
      curve: AppMotion.standardCurve,
      decoration: BoxDecoration(color: color ?? CupertinoColors.transparent),
      foregroundDecoration: BoxDecoration(
        border: Border.all(
          color: focusRing ? accent : CupertinoColors.transparent,
          width: 2,
        ),
      ),
      child: child,
    );
  }
}
