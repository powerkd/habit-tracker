# Habit Tracker

A calm, reliable habit tracker for Android and iOS, built with Flutter.
One codebase, an iOS-native look on both platforms, system fonts, and
Traditional Chinese / English localization.

> **Status: v1 feature set complete.** All features picked for the
> first release are implemented: habit create/edit/delete, daily
> check-in with per-day target counts, weekly schedules, local
> reminder notifications, a stats/detail page, JSON backup/restore,
> dark mode + accent color, and Traditional Chinese / English.
> Reminders use next-occurrence scheduling: completing today's
> target skips today's reminder, and Android scheduling is inexact
> (may drift a few minutes) to avoid exact-alarm permission
> requirements. Tapping a habit opens its detail page: completion
> rate (all time and last 30 days; an unfinished today is not
> counted against the rate yet), completed days, total check-ins,
> and a month calendar with read-only day detail. Backup export
> shares a versioned JSON file through the system share sheet;
> import validates the file, shows what it contains, and only then
> replaces all current data (no merge, no compatibility with the
> old app's backups). The All list supports drag-to-reorder from its
> Edit mode, and the chrome (tab bar, navigation actions, primary
> buttons) uses a restrained iOS 26-style glass effect while content
> areas stay clean grouped lists. Signing, installation, and
> distribution are
> still to be decided. See [docs/SPEC.md](docs/SPEC.md) for the
> agreed product spec (Traditional Chinese).

## Tech stack

- **Flutter** (stable) + **Dart**, Android + iOS only
- **Riverpod** for state management (manual providers / `Notifier`, no
  Riverpod code generation)
- **Drift** (SQLite) for local storage, with `build_runner` codegen
- **gen-l10n** (ARB files) for zh-TW / English strings
- **Cupertino UI** on both platforms; dark mode + accent color

## Project structure

Feature-first, with the same layering for every feature:

```text
lib/
  main.dart
  app/                  # root widget, tab shell
  core/                 # shared infrastructure (database, backup, notifications)
  design_system/        # theme, accent colors, shared components
  features/
    habits/
      presentation/     # pages & widgets
      application/      # Riverpod notifiers / use cases
      domain/           # entities & pure logic (unit-tested)
      data/             # repositories, Drift DAOs
    settings/           # same four layers
  l10n/                 # ARB files + generated localizations
test/                   # mirrors lib/ where practical
```

Conventions: files stay around 300 lines or less, one main
widget/class per file, domain logic ships with unit tests, and
platform differences (notifications, files) sit behind service
interfaces.

## Getting started

You need the Flutter stable SDK on your PATH.

```bash
git clone https://github.com/powerkd/habit-tracker.git
cd habit-tracker

# One-time: restore binary platform assets (see note below)
bash tool/bootstrap_platform_assets.sh

flutter pub get
dart run build_runner build   # Drift codegen (output is committed too)
flutter run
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
CI runs the same script before building. Once the project is cloned
and developed normally, the regenerated icons can simply be committed
like any other file and this step becomes unnecessary.

## CI

GitHub Actions (`.github/workflows/ci.yml`) runs on every push and
pull request to `main`:

- **Analyze & test** (Ubuntu): codegen, `flutter analyze`,
  `flutter test`
- **Build Android** (Ubuntu): debug APK
- **Build iOS** (macOS): unsigned release build
  (`flutter build ios --release --no-codesign`) — signing and
  distribution are decided later

## Assumptions (pre-release, changeable)

- Dart package name `habit_tracker`, org `com.powerkd`
  (Android applicationId `com.powerkd.habit_tracker`,
  iOS bundle ID `com.powerkd.habitTracker`)
- Version starts at `0.1.0+1`
- Appearance settings persist in the key-value `settings` table and
  load before the first frame
- The Drift database is `schemaVersion = 1` (first real schema; the
  scaffold had no tables and nothing was released)
- No compatibility with the old app's JSON backups; the new backup
  format is version 1 from the first release, restore replaces all data
