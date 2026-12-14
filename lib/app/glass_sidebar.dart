import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/app/glass_tab_bar.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/design_system/hover_highlight.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Desktop navigation: a floating glass sidebar panel (same glass
/// language as the mobile tab bar) with the app title and one row
/// per destination. Shown instead of the bottom tab bar on wide
/// windows, where Windows is the primary platform.
class GlassSidebar extends StatelessWidget {
  const GlassSidebar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<GlassTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const double width = 232;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
        child: GlassSurface(
          blurSigma: 22,
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 18),
                  child: Text(
                    l10n.appTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                for (var i = 0; i < items.length; i++)
                  _item(context, i, secondary),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 4),
                  child: Text(
                    'Ctrl+N · Ctrl+1/2',
                    style: TextStyle(fontSize: 11, color: secondary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int index, Color secondary) {
    final accent = CupertinoTheme.of(context).primaryColor;
    final selected = index == currentIndex;
    final item = items[index];
    final color = selected ? accent : secondary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        button: true,
        selected: selected,
        label: item.label,
        child: HoverRegion(
          builder: (context, hovered) => GestureDetector(
            key: ValueKey('glass-sidebar-$index'),
            behavior: HitTestBehavior.opaque,
            onTap: () => onTap(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: ShapeDecoration(
                color: selected
                    ? accent.withValues(alpha: 0.16)
                    : hovered
                    ? CupertinoColors.systemGrey
                          .resolveFrom(context)
                          .withValues(alpha: 0.14)
                    : CupertinoColors.transparent,
                shape: const RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
              child: Row(
                children: [
                  Icon(item.icon, size: 21, color: color),
                  const SizedBox(width: 10),
                  Text(
                    item.label,
                    style: TextStyle(
                      color: color,
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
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
