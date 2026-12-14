import 'dart:ui' show PointerDeviceKind;

import 'package:cupertino_ui/cupertino_ui.dart';

/// Desktop adaptation: on wide windows (Windows) the phone layout
/// is centered in a readable column instead of stretching full
/// width, over the grouped background. Narrow windows and phones
/// are untouched.
class DesktopContentFrame extends StatelessWidget {
  const DesktopContentFrame({super.key, required this.child});

  final Widget child;

  static const double maxContentWidth = 720;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= maxContentWidth + 48) return child;
        return ColoredBox(
          color: CupertinoColors.systemGroupedBackground.resolveFrom(context),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Mouse-friendly scrolling on desktop: drag with mouse/trackpad as
/// well as touch, with a visible scrollbar on wide windows.
class DesktopScrollBehavior extends CupertinoScrollBehavior {
  const DesktopScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (MediaQuery.sizeOf(context).width <= 768) return child;
    return CupertinoScrollbar(controller: details.controller, child: child);
  }
}
