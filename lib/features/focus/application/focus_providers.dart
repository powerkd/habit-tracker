import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/features/focus/data/drift_focus_repository.dart';
import 'package:habit_tracker/features/focus/domain/focus_session.dart';
import 'package:habit_tracker/features/habits/application/habit_providers.dart';
import 'package:habit_tracker/features/settings/application/settings_controller.dart';
import 'package:habit_tracker/features/settings/domain/app_settings.dart';
import 'package:habit_tracker/l10n/app_localizations.dart';

final focusRepositoryProvider = Provider<DriftFocusRepository>((ref) {
  return DriftFocusRepository(ref.watch(appDatabaseProvider));
});

final recentFocusSessionsProvider = StreamProvider<List<FocusSession>>((ref) {
  return ref.watch(focusRepositoryProvider).watchRecentSessions();
});

/// Habit preselected for the next focus session (set from the
/// habit detail page's "Start focus" button).
class PendingFocusHabitController extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? habitId) => state = habitId;
}

final pendingFocusHabitProvider =
    NotifierProvider<PendingFocusHabitController, String?>(
      PendingFocusHabitController.new,
    );

/// Timer view state: the active session plus a ticking clock so
/// the UI and tray re-render every second while running.
class FocusTimerState {
  const FocusTimerState({this.session, required this.now});

  final FocusSession? session;
  final DateTime now;

  bool get isRunning => session?.status == FocusStatus.running;
  bool get isPaused => session?.status == FocusStatus.paused;
  int get remainingSeconds => session?.remainingSecondsAt(now) ?? 0;
  double get progress => session?.progressAt(now) ?? 0;
}

/// Owns the focus timer. The session row in the database is the
/// source of truth (wall-clock timestamps), so the timer survives
/// minimize-to-tray and app restarts; this controller only ticks
/// for display and fires completion (notification + optional
/// habit check-in) when time runs out — including on launch if
/// the session ended while the app was closed.
class FocusTimerController extends Notifier<FocusTimerState> {
  Timer? _ticker;
  StreamSubscription<FocusSession?>? _subscription;
  final Set<String> _completing = {};

  @override
  FocusTimerState build() {
    final repository = ref.watch(focusRepositoryProvider);
    _subscription = repository.watchActiveSession().listen(
      _onSession,
      // A database hiccup must never crash the shell; the next
      // emission recovers the timer state.
      onError: (Object _) {},
    );
    ref.onDispose(() {
      _ticker?.cancel();
      unawaited(_subscription?.cancel());
    });
    return FocusTimerState(now: DateTime.now());
  }

  void _onSession(FocusSession? session) {
    state = FocusTimerState(session: session, now: DateTime.now());
    _syncTicker();
    if (session != null && session.isDueAt(DateTime.now())) {
      unawaited(_complete(session));
    }
  }

  void _syncTicker() {
    final running = state.isRunning;
    if (running && _ticker == null) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        final session = state.session;
        state = FocusTimerState(session: session, now: DateTime.now());
        if (session != null && session.isDueAt(state.now)) {
          unawaited(_complete(session));
        }
      });
    } else if (!running) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  Future<void> start({required int plannedMinutes, String? habitId}) async {
    if (state.session != null) return; // One active session.
    await ref
        .read(focusRepositoryProvider)
        .startSession(plannedMinutes: plannedMinutes, habitId: habitId);
  }

  Future<void> pause() async {
    final session = state.session;
    if (session == null || session.status != FocusStatus.running) return;
    final now = DateTime.now();
    await ref
        .read(focusRepositoryProvider)
        .saveSession(
          session.copyWith(
            status: FocusStatus.paused,
            accumulatedSeconds: session.elapsedSecondsAt(now),
            clearLastResumedAt: true,
          ),
        );
  }

  Future<void> resume() async {
    final session = state.session;
    if (session == null || session.status != FocusStatus.paused) return;
    await ref
        .read(focusRepositoryProvider)
        .saveSession(
          session.copyWith(
            status: FocusStatus.running,
            lastResumedAt: DateTime.now().toUtc(),
          ),
        );
  }

  /// Adds five minutes to the running/paused session.
  Future<void> extendFiveMinutes() async {
    final session = state.session;
    if (session == null) return;
    await ref
        .read(focusRepositoryProvider)
        .saveSession(
          session.copyWith(plannedMinutes: session.plannedMinutes + 5),
        );
  }

  Future<void> cancel() async {
    final session = state.session;
    if (session == null) return;
    final now = DateTime.now();
    await ref
        .read(focusRepositoryProvider)
        .saveSession(
          session.copyWith(
            status: FocusStatus.cancelled,
            endedAt: now.toUtc(),
            actualSeconds: session.elapsedSecondsAt(now),
            clearLastResumedAt: true,
          ),
        );
  }

  Future<void> _complete(FocusSession session) async {
    if (!_completing.add(session.id)) return;
    try {
      final now = DateTime.now();
      await ref
          .read(focusRepositoryProvider)
          .saveSession(
            session.copyWith(
              status: FocusStatus.completed,
              endedAt: now.toUtc(),
              actualSeconds: session.plannedSeconds,
              accumulatedSeconds: session.plannedSeconds,
              clearLastResumedAt: true,
            ),
          );
      // Optional habit link: completing the session checks in.
      final habitId = session.habitId;
      if (habitId != null) {
        await ref.read(habitActionsProvider).increment(habitId);
      }
      await _notifyCompleted(session);
    } finally {
      _completing.remove(session.id);
    }
  }

  Future<void> _notifyCompleted(FocusSession session) async {
    final language = ref.read(settingsControllerProvider).language;
    final locale = switch (language) {
      AppLanguage.traditionalChinese => const ui.Locale('zh'),
      AppLanguage.english => const ui.Locale('en'),
      AppLanguage.system =>
        AppLocalizations.supportedLocales.contains(
              ui.Locale(ui.PlatformDispatcher.instance.locale.languageCode),
            )
            ? ui.Locale(ui.PlatformDispatcher.instance.locale.languageCode)
            : const ui.Locale('en'),
    };
    final l10n = lookupAppLocalizations(locale);
    await ref
        .read(reminderSchedulerProvider)
        .showInstant(
          id: 0xF0C05,
          title: l10n.focusCompleteTitle,
          body: l10n.focusCompleteBody(session.plannedMinutes),
          channelName: l10n.reminderChannelName,
        );
  }
}

final focusTimerProvider =
    NotifierProvider<FocusTimerController, FocusTimerState>(
      FocusTimerController.new,
    );
