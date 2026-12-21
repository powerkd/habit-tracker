import 'package:cupertino_ui/cupertino_ui.dart';

/// Draggable divider between the list and detail panes of the
/// two-pane desktop layout: 9pt hit area with a hairline in the
/// middle and a resize cursor. The parent owns the width and
/// persists it on drag end.
class TwoPaneDivider extends StatelessWidget {
  const TwoPaneDivider({
    super.key,
    required this.onDragDelta,
    required this.onDragEnd,
  });

  /// Horizontal drag movement in logical pixels.
  final ValueChanged<double> onDragDelta;
  final VoidCallback onDragEnd;

  @override
  Widget build(BuildContext context) {
    final separator = CupertinoColors.separator.resolveFrom(context);
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        key: const ValueKey('two-pane-divider'),
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (details) => onDragDelta(details.delta.dx),
        onHorizontalDragEnd: (_) => onDragEnd(),
        child: SizedBox(
          width: 9,
          child: Center(child: Container(width: 0.5, color: separator)),
        ),
      ),
    );
  }
}
