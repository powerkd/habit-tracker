import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:habit_tracker/design_system/motion.dart';

/// Inset grouped section whose rows animate in/out when the item
/// set changes: a new habit expands + fades in, a deleted one
/// collapses + fades out, instead of the list snapping. Content
/// updates for existing ids (check-in counts) rebuild in place.
///
/// First mount is instant — entrance choreography belongs to
/// segment/pane transitions, not every list appearance. Reduced
/// motion makes insertions/removals immediate.
class AnimatedGroupedSection<T> extends StatefulWidget {
  const AnimatedGroupedSection({
    super.key,
    required this.items,
    required this.idOf,
    required this.itemBuilder,
  });

  final List<T> items;
  final String Function(T item) idOf;
  final Widget Function(BuildContext context, T item) itemBuilder;

  @override
  State<AnimatedGroupedSection<T>> createState() =>
      _AnimatedGroupedSectionState<T>();
}

class _Entry<T> {
  _Entry(this.id, this.item, {required this.entered});

  final String id;
  T item;
  bool entered;
  bool removing = false;
}

class _AnimatedGroupedSectionState<T> extends State<AnimatedGroupedSection<T>> {
  List<_Entry<T>> _entries = [];
  final Map<String, Timer> _removalTimers = {};

  @override
  void initState() {
    super.initState();
    _entries = [
      for (final item in widget.items)
        _Entry(widget.idOf(item), item, entered: true),
    ];
  }

  @override
  void didUpdateWidget(AnimatedGroupedSection<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final reduced = AppMotion.reducedMotion(context);
    final byId = {for (final entry in _entries) entry.id: entry};
    final next = <_Entry<T>>[];
    var hasNew = false;
    for (final item in widget.items) {
      final id = widget.idOf(item);
      final existing = byId.remove(id);
      if (existing != null) {
        existing.item = item;
        if (existing.removing) {
          existing.removing = false;
          existing.entered = true;
          _removalTimers.remove(id)?.cancel();
        }
        next.add(existing);
      } else {
        hasNew = true;
        next.add(_Entry(id, item, entered: reduced));
      }
    }
    // Whatever remains in byId was removed: keep it briefly so it
    // can collapse, at roughly its old position.
    for (final removed in byId.values) {
      if (reduced) continue;
      if (!removed.removing) {
        removed.removing = true;
        _removalTimers[removed.id] = Timer(AppMotion.standard, () {
          _removalTimers.remove(removed.id);
          if (mounted) {
            setState(() => _entries.removeWhere((e) => e.id == removed.id));
          }
        });
      }
      final oldIndex = _entries.indexOf(removed);
      next.insert(oldIndex.clamp(0, next.length), removed);
    }
    _entries = next;
    if (hasNew && !reduced) {
      // Let new rows mount collapsed, then expand next frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          for (final entry in _entries) {
            entry.entered = true;
          }
        });
      });
    }
  }

  @override
  void dispose() {
    for (final timer in _removalTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_entries.isEmpty) return const SizedBox.shrink();
    final duration = AppMotion.duration(context, AppMotion.standard);
    return CupertinoListSection.insetGrouped(
      children: [
        for (final entry in _entries)
          TweenAnimationBuilder<double>(
            key: ValueKey('animated-row-${entry.id}'),
            tween: Tween<double>(end: entry.removing || !entry.entered ? 0 : 1),
            duration: duration,
            curve: AppMotion.standardCurve,
            builder: (context, t, child) => ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: t,
                child: Opacity(opacity: t, child: child),
              ),
            ),
            child: widget.itemBuilder(context, entry.item),
          ),
      ],
    );
  }
}
