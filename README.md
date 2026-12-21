# Daymark 日痕

[![CI](https://github.com/powerkd/habit-tracker/actions/workflows/ci.yml/badge.svg)](https://github.com/powerkd/habit-tracker/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
![Platforms](https://img.shields.io/badge/platforms-Windows%20%7C%20Android%20%7C%20iOS-lightgrey)

**Daymark （日痕）** is a calm, reliable habit tracker for Windows,
Android, and iOS, built with Flutter. One mark a day: no streak
flames, no confetti, no gamification — just a quiet record of what
you did. Windows is the primary platform; mobile is retained with
the same codebase and feature set.

![Today view with daily summary and horizon progress line](docs/screenshots/today.svg)
![Habit detail with trend bars and month calendar](docs/screenshots/detail.svg)
![Desktop two-pane layout with glass sidebar](docs/screenshots/desktop.svg)

*UI illustrations based on the actual interface.*

## Features

- **Habits** — create, edit, delete; color, note, per-day target
  count (1–20), weekly schedule, one reminder per habit
- **Daily check-in** — tap to +1 (over-target allowed), swipe /
  long-press / hover `−` button / `-` key to undo; completing
  today's target quietly fills the check
- **Today summary** — date, completed x/y, and a thin horizon
  progress line echoing the app icon
- **Reminders** — local notifications with a check-in action button
  and progress text ("1 more today (1/2)"); completing today skips
  today's reminder. Android scheduling is inexact (may drift a few
  minutes) to avoid exact-alarm permission; Windows toasts fire
  while the app runs (system tray counts)
- **Stats & detail** — completion rate (all time and last 30 days,
  with change vs. the previous 30 days; an unfinished today is not
  counted against you yet), completed days, total check-ins,
  7-day and weekday trend bars, Monday-first month calendar with
  read-only day detail (no make-up check-ins, by design)
- **Focus timer** — 25/50/90-minute presets or a custom length,
  pause/resume, +5 minutes, quiet completion notification; link a
  session to a habit and finishing checks it in automatically. The
  remaining time shows in the Windows tray tooltip and menu, and a
  running session survives minimizing to tray or restarting the app
- **Today's to-dos** — one-off tasks kept separate from habits;
  quick add, priority, drag to reorder, unfinished items carry over
  to the next day marked overdue; optional reminder time (an open
  carried-over task reminds again the next day at the same time)
- **Countdown days** — one-off or yearly dates (exams, trips,
  birthdays) with days remaining, surfaced in the Today summary;
  optional advance reminder (on the day / 1 / 3 / 7 days before,
  default 09:00); archive when done
- **Daily mark** — one sentence plus a calm mood scale (and
  optional energy) at the foot of Today; history stays browsable
  in Review, tap any day to edit its mark
- **Review** — weekly summary (habit completion, focus minutes,
  tasks done, mood distribution, change vs. the previous week,
  your own week reflection), cross-habit last-30-days overview
  with weekday rhythm, and Year in Pixels (mood / completion /
  focus shading, tap a day for its detail)
- **Data export** — CSV (check-ins, focus, tasks, daily marks)
  and Markdown (weekly review, daily-mark journal) for reading
  and analysis; these cannot be imported back
- **Backup & restore** — versioned JSON export/import (format v4,
  v1–v3 backups still import); import validates first, shows what
  the file contains, then replaces all data (no merge)
- **Appearance** — dark mode, accent color, manual language
  switching （跟隨系統 / 繁體中文 / English), restrained iOS 26-style
  glass on chrome (tab bar, sidebar, buttons) with clean grouped
  lists for content
- **Desktop** — adaptive layout (glass sidebar + two-pane
  list/detail at wide widths), keyboard shortcuts, system tray
  with remaining count and direct check-in, close-to-tray,
  launch-at-sign-in, persisted window state
- **Global quick capture** (Windows, v2.0) — press `Ctrl+Shift+D`
  (configurable, conflict-detected) in any app to add a todo,
  leave today's mark, check in, or start focus, even while
  Daymark sits in the tray; Enter saves and returns you to work
- **Tray mini panel** (Windows, v2.0) — left-click the tray icon
  for a compact panel: today's progress, remaining habits with
  quick check-in, focus status, open todos; click away to dismiss
- **Auto backup & folder sync** (Windows, v2.0) — scheduled JSON
  backups (daily/weekly, keep 7/14/30) into a folder you choose,
  e.g. a OneDrive/Google Drive sync folder. If a newer backup
  from another device appears there, Daymark prompts before
  importing — it never overwrites automatically, and folder paths
  never travel inside a backup

## Download & install (Windows)

CI builds every push to `main`. From the latest
[Actions run](https://github.com/powerkd/habit-tracker/actions),
download either artifact:

- **`habit-tracker-windows-installer`** — `Daymark-Setup.exe`
  (Inno Setup, per-user install, no admin needed; Start menu
  shortcut, optional desktop shortcut and launch-at-sign-in).
  The installer is unsigned, so SmartScreen may warn on first run
  ("More info" → "Run anyway").
- **`habit-tracker-windows`** — portable zip; unzip and run
  `habit_tracker.exe`.

Android (debug APK) and iOS (unsigned IPA for sideloading) builds
are produced by CI as well; neither is published to a store yet.

## Privacy

All data stays on your device. Daymark has no account, no server,
no analytics, and no network calls; habits and check-ins live in a
local SQLite database (Drift) in the app documents directory.
The only way data leaves the device is a backup file you export
yourself. There is no cloud account or sync service — auto backup to your
own synced folder (with an import prompt) moves data between
devices; JSON backup export/import also works.

## Keyboard shortcuts (desktop)

| Shortcut | Action |
| --- | --- |
| `Ctrl+Shift+D` (global, configurable) | Quick capture from any app |
| `Ctrl+N` | New habit |
| `Ctrl+1` / `Ctrl+2` / `Ctrl+3` / `Ctrl+4` | Go to Habits / Focus / Review / Settings |
| `Ctrl+F` | Go to Focus timer |
| `Ctrl+R` | Go to Review |
| `↑` / `↓` | Move habit selection |
| `Enter` / `Space` | Check in the selected habit |
| `-` / `Backspace` | Undo one check-in |
| `Esc` | Close dialog / go back |

## Build from source

You need the Flutter stable SDK on your PATH.

```bash
git clone https://github.com/powerkd/habit-tracker.git
cd habit-tracker

# One-time: restore binary platform assets (see note below)
bash tool/bootstrap_platform_assets.sh

flutter pub get
dart run build_runner build   # Drift codegen (output is committed too)
flutter run                   # or: flutter run -d windows
```

Run checks the same way CI does:

```bash
flutter analyze
flutter test
```

### Note on binary assets

App icons, launch images, and the Gradle wrapper jar are **not
committed** to this repository: the initial scaffold was pushed
through a text-only channel that cannot carry binary files.
`tool/bootstrap_platform_assets.sh` regenerates exactly those files
from a throwaway `flutter create` project and copies only the
binaries in — it never touches `lib/` or any committed text file.
CI runs the same script before building. The script also runs
`tool/generate_icons.py`, which draws the Daymark icon
(source: `assets/icon.svg`) into the Windows `.ico`, Android
mipmaps/adaptive foreground, and the iOS AppIcon set.

## Tech stack

- **Flutter** (stable) + **Dart**, Windows + Android + iOS
- **Riverpod** for state management (manual providers / `Notifier`,
  no Riverpod code generation)
- **Drift** (SQLite) for local storage, with `build_runner` codegen
- **gen-l10n** (ARB files) for zh-TW / English strings
- **Cupertino UI** on all platforms; dark mode + accent color

## Project structure

Feature-first, with the same layering for every feature:

```text
lib/
  main.dart
  app/                  # root widget, adaptive shell (sidebar / tab bar)
  core/                 # shared infrastructure (database, backup, notifications, desktop)
  design_system/        # theme, glass, motion tokens, shared components
  features/
    habits/
      presentation/     # pages & widgets
      application/      # Riverpod notifiers / use cases
      domain/           # entities & pure logic (unit-tested)
      data/             # repositories, Drift DAOs
    focus/ todos/ countdowns/ daily_notes/ review/ settings/
                        # same four layers
  l10n/                 # ARB files + generated localizations
docs/screenshots/       # UI illustrations (SVG)
test/                   # mirrors lib/ where practical
```

Conventions: files stay around 300 lines or less, one main
widget/class per file, domain logic ships with unit tests, and
platform differences (notifications, files, tray) sit behind
service interfaces. See [docs/SPEC.md](docs/SPEC.md) for the agreed
product spec (Traditional Chinese).

## CI

GitHub Actions (`.github/workflows/ci.yml`) runs on every push and
pull request to `main`:

- **Analyze & test** (Ubuntu): codegen, `flutter analyze`,
  `flutter test`
- **Build Android** (Ubuntu): debug APK
- **Build iOS** (macOS): unsigned release build, packaged as an
  unsigned IPA artifact for sideloading
- **Build Windows** (Windows): release build, portable zip
  (`habit-tracker-windows`) plus Inno Setup installer
  (`habit-tracker-windows-installer`)

## Notes

- Dart package name `habit_tracker`, org `com.powerkd`
  (Android applicationId `com.powerkd.habit_tracker`,
  iOS bundle ID `com.powerkd.habitTracker`); the repo and package
  names predate the Daymark rename and are kept for data and
  upgrade compatibility
- Backup format is versioned from the first release (current
  v3; v1/v2 still import); restore replaces all data and is not
  compatible with the old app's backups

## License

[MIT](LICENSE) © 2026 powerkd
