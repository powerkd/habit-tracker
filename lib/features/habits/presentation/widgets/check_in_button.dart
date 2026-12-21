import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/app_theme.dart';
import 'package:habit_tracker/design_system/motion.dart';

/// The round check-in control in the Today list.
///
/// Quiet feedback, no celebration: the circle fills with the
/// habit color while the check mark draws itself, partial
/// progress shows as an arc around the ring, and decrementing
/// reverses the same animation. Pressing scales it briefly;
/// hovering (desktop) lifts it slightly.
class CheckInButton extends StatefulWidget {
  const CheckInButton({
    super.key,
    required this.color,
    required this.count,
    required this.target,
    required this.onTap,
  });

  final Color color;
  final int count;
  final int target;
  final VoidCallback onTap;

  bool get isComplete => count >= target;

  @override
  State<CheckInButton> createState() => _CheckInButtonState();
}

class _CheckInButtonState extends State<CheckInButton> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final complete = widget.isComplete;
    final fraction = widget.target <= 0
        ? 0.0
        : (widget.count / widget.target).clamp(0.0, 1.0);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.88 : (_hovered ? 1.1 : 1),
          duration: AppMotion.duration(
            context,
            _pressed ? AppMotion.fast : AppMotion.standard,
          ),
          curve: _pressed ? AppMotion.enter : AppMotion.spring,
          // 44pt hit area (HIG minimum); the painted circle stays
          // 34pt so the row layout and look are unchanged.
          child: SizedBox.square(
            dimension: 44,
            child: Center(
              child: SizedBox.square(
                dimension: 34,
                child: TweenAnimationBuilder<double>(
                  // Fraction drives the arc; completion drives fill +
                  // check draw. Separate tweens so decrementing out of
                  // complete fades the fill instead of snapping it off.
                  tween: Tween<double>(end: fraction),
                  duration: AppMotion.duration(context, AppMotion.standard),
                  curve: AppMotion.standardCurve,
                  builder: (context, animatedFraction, _) =>
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: complete ? 1 : 0),
                        duration: AppMotion.duration(
                          context,
                          AppMotion.standard,
                        ),
                        curve: AppMotion.standardCurve,
                        builder: (context, completion, _) => CustomPaint(
                          painter: _CheckInPainter(
                            color: widget.color,
                            fraction: animatedFraction,
                            completion: completion,
                            trackColor: widget.color.withValues(alpha: 0.35),
                          ),
                        ),
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckInPainter extends CustomPainter {
  const _CheckInPainter({
    required this.color,
    required this.fraction,
    required this.completion,
    required this.trackColor,
  });

  final Color color;

  /// Animated count/target, 0..1, for the progress arc.
  final double fraction;

  /// Animated 0..1 completion amount for fill + check draw.
  final double completion;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final f = fraction.clamp(0.0, 1.0);
    final c = completion.clamp(0.0, 1.0);

    // Fill grows and fades in with completion.
    if (c > 0) {
      canvas.drawCircle(
        center,
        radius * (0.55 + 0.45 * c),
        Paint()..color = color.withValues(alpha: c),
      );
    }

    // Track ring, then the progress arc over it.
    final ringRect = Rect.fromCircle(center: center, radius: radius - 1);
    canvas.drawCircle(
      center,
      radius - 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Color.lerp(trackColor, color, c)!,
    );
    if (c < 1 && f > 0) {
      canvas.drawArc(
        ringRect,
        -math.pi / 2,
        math.pi * 2 * f,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
    }

    // Check mark draws itself as completion arrives.
    if (c > 0.35) {
      final drawT = ((c - 0.35) / 0.65).clamp(0.0, 1.0);
      final path = Path()
        ..moveTo(center.dx - 6.5, center.dy + 0.5)
        ..lineTo(center.dx - 2, center.dy + 5)
        ..lineTo(center.dx + 7, center.dy - 5.5);
      final metric = path.computeMetrics().first;
      final drawn = metric.extractPath(0, metric.length * drawT);
      // Bright habit colors (orange/teal/pink) get a dark check;
      // deep colors keep white. A soft offset shadow under the
      // stroke keeps either readable on the fill.
      final checkColor = AppTheme.onFillColor(color);
      final shadowColor = checkColor == CupertinoColors.white
          ? CupertinoColors.black.withValues(alpha: 0.28 * drawT)
          : CupertinoColors.white.withValues(alpha: 0.35 * drawT);
      Paint stroke(Color strokeColor) => Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = strokeColor;
      canvas.save();
      canvas.translate(0, 1);
      canvas.drawPath(drawn, stroke(shadowColor));
      canvas.restore();
      canvas.drawPath(drawn, stroke(checkColor.withValues(alpha: drawT)));
    }
  }

  @override
  bool shouldRepaint(_CheckInPainter oldDelegate) =>
      color != oldDelegate.color ||
      fraction != oldDelegate.fraction ||
      completion != oldDelegate.completion ||
      trackColor != oldDelegate.trackColor;
}
