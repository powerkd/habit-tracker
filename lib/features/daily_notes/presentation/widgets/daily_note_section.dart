import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/design_system/glass.dart';
import 'package:habit_tracker/features/daily_notes/application/daily_note_providers.dart';
import 'package:habit_tracker/features/daily_notes/domain/daily_note.dart';
import 'package:habit_tracker/features/daily_notes/presentation/daily_note_editor.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

/// "Today's mark" at the foot of the Today list: one sentence,
/// a mood, optional energy. Saving empty clears the mark.
/// This is the literal 日痕 — the day's trace in words.
class DailyNoteSection extends ConsumerStatefulWidget {
  const DailyNoteSection({super.key});

  @override
  ConsumerState<DailyNoteSection> createState() => _DailyNoteSectionState();
}

class _DailyNoteSectionState extends ConsumerState<DailyNoteSection> {
  final _controller = TextEditingController();
  Mood? _mood;
  int? _energy;

  /// Signature of the last note synced into the fields, so
  /// external edits (history dialog, backup restore) refresh
  /// the editor without clobbering in-progress typing.
  String? _syncedSignature;
  String _syncedText = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _sync(DailyNote? note, Object dateKey) {
    final signature =
        '$dateKey|${note?.updatedAt}|${note?.text}|'
        '${note?.mood}|${note?.energy}';
    if (signature == _syncedSignature) return;
    final userTyped = _controller.text != _syncedText;
    _syncedSignature = signature;
    if (userTyped && _syncedText.isNotEmpty) return;
    _syncedText = note?.text ?? '';
    _controller.text = _syncedText;
    _mood = note?.mood;
    _energy = note?.energy;
  }

  Future<void> _save() async {
    final today = ref.read(todayProvider);
    await ref
        .read(dailyNoteActionsProvider)
        .save(
          date: today,
          text: _controller.text,
          mood: _mood,
          energy: _energy,
        );
    _syncedText = _controller.text.trim();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final note = ref.watch(todayNoteProvider).asData?.value;
    _sync(note, today);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    return CupertinoListSection.insetGrouped(
      header: Text(l10n.dailyNoteSection),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: CupertinoTextField(
            key: const ValueKey('daily-note-field'),
            controller: _controller,
            placeholder: l10n.dailyNotePlaceholder,
            maxLines: 2,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => unawaited(_save()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: MoodPicker(
            selected: _mood,
            onChanged: (mood) {
              setState(() => _mood = mood);
              unawaited(_save());
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: EnergyPicker(
                  selected: _energy,
                  onChanged: (energy) {
                    setState(() => _energy = energy);
                    unawaited(_save());
                  },
                ),
              ),
              GlassPillButton(
                key: const ValueKey('daily-note-save'),
                label: l10n.save,
                prominent: true,
                onPressed: () => unawaited(_save()),
              ),
            ],
          ),
        ),
        if (note == null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              l10n.dailyNoteEmptyHint,
              style: TextStyle(fontSize: 13, color: secondary),
            ),
          ),
      ],
    );
  }
}
