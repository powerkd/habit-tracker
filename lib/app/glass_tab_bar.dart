import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/glass.dart';

/// One destination in the floating glass tab bar.
class GlassTabItem {
  const GlassTabItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// iOS 26-style floating pill tab bar: one blurred glass surface,
/// with the selected tab highlighted by an accent-tinted inner pill.
/// Content scrolls underneath it.
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.minimized = false,
  });

  final List<GlassTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Compact icons-only pill while the user scrolls down, like the
  /// iOS 26 tab bar minimize behavior. Taps keep working.
  final bool minimized;

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoTheme.of(context).primaryColor;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, bottomInset > 0 ? 8 : 16),
      child: Center(
        heightFactor: 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
          constraints: BoxConstraints(maxWidth: minimized ? 168 : 340),
          child: GlassSurface(
            blurSigma: 22,
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(child: _tab(context, i, accent, secondary)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, int index, Color accent, Color secondary) {
    final selected = index == currentIndex;
    final item = items[index];
    final color = selected ? accent : secondary;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        key: ValueKey('glass-tab-$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(vertical: minimized ? 8 : 7),
          decoration: ShapeDecoration(
            color: selected
                ? accent.withValues(alpha: 0.16)
                : CupertinoColors.transparent,
            shape: const RoundedSuperellipseBorder(
              borderRadius: BorderRadius.all(Radius.circular(999)),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.icon, size: minimized ? 22 : 24, color: color),
              AnimatedSize(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                child: minimized
                    ? const SizedBox(width: double.infinity, height: 0)
                    : Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          item.label,
                          maxLines: 1,
                          style: TextStyle(
                            color: color,
                            fontSize: 11,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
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
