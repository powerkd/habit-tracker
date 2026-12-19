import 'dart:ui' show PointerDeviceKind;

import 'package:cupertino_ui/cupertino_ui.dart';

/// Window width at which the desktop shell takes over: left
/// sidebar navigation instead of the bottom glass tab bar.
/// Windows is the primary platform and its default window
/// (1100×760) lands well above this; phones stay below it.
const double kWideLayoutBreakpoint = 900;

/// Whether the window is wide enough for the desktop shell.
bool isWideLayout(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kWideLayoutBreakpoint;

/// Trailing scroll clearance: the floating tab bar only exists in
/// the narrow shell, so wide windows need just a little breathing
/// room at the end of a scroll view.
double bottomScrollClearance(BuildContext context) =>
    isWideLayout(context) ? 32 : 104;

/// Desktop adaptation for in-between widths (small desktop window,
/// tablet): the phone layout is centered in a readable column
/// instead of stretching full width, over the grouped background.
/// Narrow windows and phones are untouched, and wide windows use
/// the full width — the sidebar shell and two-pane habits view
/// lay themselves out.
class DesktopContentFrame extends StatelessWidget {
  const DesktopContentFrame({super.key, required this.child});

  final Widget child;

  static const double maxContentWidth = 720;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= kWideLayoutBreakpoint) return child;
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
    return CupertinoScrollbar(
      controller: details.controller,
      thickness: 5,
      thicknessWhileDragging: 8,
      radius: const Radius.circular(999),
      radiusWhileDragging: const Radius.circular(999),
      child: child,
    );
  }
}
