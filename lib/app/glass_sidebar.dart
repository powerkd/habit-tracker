import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/text_styles.dart';
import 'package:habit_tracker/app/glass_tab_bar.dart';
import 'package:habit_tracker/app/keyboard_shortcuts_dialog.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/design_system/hover_highlight.dart';
import 'package:habit_tracker/design_system/motion.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// Desktop navigation: a floating glass sidebar panel (same glass
/// language as the mobile tab bar) with the app title and one row
/// per destination. The selection pill slides between rows.
/// Shown instead of the bottom tab bar on wide windows, where
/// Windows is the primary platform.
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

  /// Fixed row height so the selection pill can slide to a known
  /// offset; rows are separated by [_rowGap].
  static const double _rowHeight = 42;
  static const double _rowGap = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accent = CupertinoTheme.of(context).primaryColor;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
        child: GlassSurface(
          blurSigma: 22,
          borderRadius: const BorderRadius.all(
            Radius.circular(AppRadius.sidebar),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 18),
                  child: Text(
                    l10n.appTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.sidebarTitle,
                  ),
                ),
                Stack(
                  children: [
                    AnimatedPositioned(
                      duration: AppMotion.duration(context, AppMotion.standard),
                      curve: AppMotion.standardCurve,
                      top: currentIndex * (_rowHeight + _rowGap),
                      left: 0,
                      right: 0,
                      height: _rowHeight,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: accent.withValues(alpha: 0.16),
                          shape: const RoundedSuperellipseBorder(
                            borderRadius: BorderRadius.all(
                              Radius.circular(AppRadius.card),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        for (var i = 0; i < items.length; i++) ...[
                          if (i > 0) const SizedBox(height: _rowGap),
                          _item(context, i, secondary),
                        ],
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 4, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Ctrl+N · Ctrl+1/2/3/4\n↑↓ · Enter · -',
                          style: AppTextStyles.caption.copyWith(
                            height: 1.5,
                            color: secondary,
                          ),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: l10n.keyboardShortcutsLabel,
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            key: const ValueKey('sidebar-shortcuts-button'),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => showKeyboardShortcutsDialog(context),
                            child: SizedBox.square(
                              dimension: 44,
                              child: Icon(
                                CupertinoIcons.question_circle,
                                size: 18,
                                color: secondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: HoverRegion(
        builder: (context, hovered) => GestureDetector(
          key: ValueKey('glass-sidebar-$index'),
          behavior: HitTestBehavior.opaque,
          onTap: () => onTap(index),
          child: AnimatedContainer(
            duration: AppMotion.duration(context, AppMotion.fast),
            curve: AppMotion.standardCurve,
            height: _rowHeight,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: ShapeDecoration(
              // Selection is drawn by the sliding pill behind;
              // this layer only carries the hover wash.
              color: hovered && !selected
                  ? CupertinoColors.systemGrey
                        .resolveFrom(context)
                        .withValues(alpha: 0.14)
                  : CupertinoColors.transparent,
              shape: const RoundedSuperellipseBorder(
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.card)),
              ),
            ),
            child: Row(
              children: [
                AnimatedIconColor(icon: item.icon, size: 21, color: color),
                const SizedBox(width: 10),
                AnimatedDefaultTextStyle(
                  duration: AppMotion.duration(context, AppMotion.standard),
                  curve: AppMotion.standardCurve,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
