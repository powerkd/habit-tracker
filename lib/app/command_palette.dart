/// One entry in the Ctrl+K command palette. Pure data so filtering
/// and ordering are unit-testable without widgets.
class PaletteCommand {
  const PaletteCommand({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.keywords,
    required this.run,
  });

  /// Stable id, also the recency key (e.g. `checkin:<habitId>`).
  final String id;
  final String title;
  final String subtitle;

  /// Extra search terms (both languages, pinyin-free synonyms).
  final String keywords;
  final void Function() run;
}

/// Scores [command] against [query]; null = no match. Exact and
/// prefix title matches rank first, then substring, then a
/// subsequence ("fuzzy") match over title + keywords.
int? paletteScore(PaletteCommand command, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return 0;
  final title = command.title.toLowerCase();
  final haystack =
      '$title ${command.subtitle.toLowerCase()} '
      '${command.keywords.toLowerCase()}';
  if (title == q) return 100;
  if (title.startsWith(q)) return 90;
  if (title.contains(q)) return 80;
  if (haystack.contains(q)) return 70;
  // Subsequence fuzzy match, e.g. "專注" typed as separated chars
  // or "fc" for focus.
  var i = 0;
  for (final rune in haystack.runes) {
    if (i < q.length && rune == q.codeUnitAt(i)) i++;
  }
  return i == q.length ? 40 : null;
}

/// Filters and orders [commands] for [query]. With an empty query,
/// recently used commands (most recent first) come before the
/// rest in their natural order.
List<PaletteCommand> filterPaletteCommands(
  List<PaletteCommand> commands,
  String query, {
  List<String> recentIds = const [],
}) {
  if (query.trim().isEmpty) {
    final byId = {for (final c in commands) c.id: c};
    final recent = [
      for (final id in recentIds)
        if (byId[id] != null) byId[id]!,
    ];
    final seen = recent.map((c) => c.id).toSet();
    return [...recent, ...commands.where((c) => !seen.contains(c.id))];
  }
  final scored = <(int, int, PaletteCommand)>[];
  for (var i = 0; i < commands.length; i++) {
    final score = paletteScore(commands[i], query);
    if (score != null) scored.add((score, i, commands[i]));
  }
  scored.sort((a, b) {
    final byScore = b.$1.compareTo(a.$1);
    return byScore != 0 ? byScore : a.$2.compareTo(b.$2);
  });
  return [for (final s in scored) s.$3];
}
