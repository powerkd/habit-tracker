import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/text_styles.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/design_system/motion.dart';

/// One destination in the floating glass tab bar.
class GlassTabItem {
  const GlassTabItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// iOS 26-style floating pill tab bar: one blurred glass surface,
/// with the selected tab highlighted by an accent-tinted inner
/// pill that slides between tabs. Content scrolls underneath it.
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
          duration: AppMotion.duration(context, AppMotion.gentle),
          curve: AppMotion.enter,
          constraints: BoxConstraints(maxWidth: minimized ? 168 : 340),
          child: GlassSurface(
            blurSigma: 22,
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Stack(
                children: [
                  // Sliding selection pill behind the tabs.
                  Positioned.fill(
                    child: AnimatedAlign(
                      duration: AppMotion.duration(context, AppMotion.standard),
                      curve: AppMotion.standardCurve,
                      alignment: Alignment(
                        items.length <= 1
                            ? 0
                            : -1 + 2 * currentIndex / (items.length - 1),
                        0,
                      ),
                      child: FractionallySizedBox(
                        widthFactor: 1 / items.length,
                        heightFactor: 1,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: accent.withValues(alpha: 0.16),
                            shape: const RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(AppRadius.pill),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(child: _tab(context, i, accent, secondary)),
                    ],
                  ),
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
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: minimized ? 8 : 7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedIconColor(
                icon: item.icon,
                size: minimized ? 22 : 24,
                color: color,
              ),
              AnimatedSize(
                duration: AppMotion.duration(context, AppMotion.standard),
                curve: AppMotion.enter,
                child: minimized
                    ? const SizedBox(width: double.infinity, height: 0)
                    : Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: AnimatedDefaultTextStyle(
                          duration: AppMotion.duration(
                            context,
                            AppMotion.standard,
                          ),
                          curve: AppMotion.standardCurve,
                          style: AppTextStyles.caption.copyWith(
                            color: color,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
