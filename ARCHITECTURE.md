# Architecture

Offline-first Islamic app for Android. Arabic only, right to left. No servers,
no Firebase, no HTTP client.

## Layers

```text
lib/
├── main.dart     loads preferences, then runs App
├── app.dart      MaterialApp.router: locale, themes, font scale
├── core/         infrastructure with no feature knowledge
│   ├── constants/  app name, channel name, asset paths, shared enums
│   ├── error/      Result<T>, AppFailure
│   ├── theme/      colours, typography, motion, Mushaf colours, theme mode
│   ├── router/     routes, redirects, tab shell
│   ├── database/   Drift tables, FTS5 index, DAOs, JSON import (seed/)
│   ├── storage/    PreferencesService and its keys
│   ├── services/   platform contracts (adhan, location, haptics, audio, ...)
│   └── utils/      Arabic normalizer, Hijri dates, time formatting, clock
├── shared/       UI used by several features; no feature knowledge
└── features/     one folder per vertical slice
```

Inside a feature:

| Folder | Holds | May import |
|---|---|---|
| `domain/` | models, repository interfaces | plain Dart, `core/constants`, `core/error` |
| `data/` | implementations (Drift, `adhan`) | `domain/`, `core/` |
| `application/` | Riverpod providers and controllers | `domain/`, `data/`, `core/`, other features' barrels |
| `presentation/` | screens and widgets | `application/`, `domain/`, `core/`, `shared/`, other features' barrels |

Leave out folders a feature does not need. `zad` and `settings` only have
`presentation/`. `sadaqah` has no `application/`: its content is constant,
so its screens read `data/` directly.

## Import rules

`test/architecture/import_boundaries_test.dart` fails when one is broken.

1. A feature reaches another feature only through its barrel,
   `features/<name>/<name>.dart`. Export the minimum, with `show`.
2. `core/` and `shared/` never import a feature. The one exception is
   `core/router/`, which imports barrels.
3. `domain/` never imports Flutter, Riverpod, Drift, `data/` or
   `presentation/`.
4. No networking packages.
5. Always `package:sakina/...` imports. Import Material from
   `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`:
   go_router and Riverpod use `material_ui`, and the two `MaterialApp`s are
   different types.

## Data flow

```text
Widget ─ref.watch→ provider/controller → repository interface → Drift DAO → SQLite
Widget ─ref.read(controller.notifier).action()→ write → stream emits → Widget
```

- **SQLite** holds content and anything that grows: Quran, tafsir, adhkar
  progress, tasbih, bookmarks, khatmah. Counters are written on every tap.
- **PreferencesService** holds small settings. Controllers write, then read the
  whole settings object back. A new key must be added to `PreferenceKeys.all`,
  or it cannot be stored.
- **Enums** are stored by `StoredEnum.key`, never by name or index.
- Read the time through `clockProvider`. For anything that changes while it is on
  screen, use `TickingBuilder`: it owns the timer, stops it while hidden or in the
  background, and is the only place that needs one.
- The tasbih counts in memory first and writes each tap right after, so the
  vibration never waits for the disk. `TasbihController` is its only writer.
- Operations that can fail in normal use return `Result<T>`. A missing native
  implementation is `Err(unsupported)`, never an exception.

## Launch

The router starts at `/dedication` (`AppConstants.showDedicationOnLaunch`), which
moves on to `/home` by itself or on a tap. The router then redirects first-time
users from `/home` to `/onboarding`.

## Theme

Widgets take colours from `Theme.of(context).colorScheme`, never from
`AppColors`. Gold has two roles: `secondary` is decorative (rings, hairlines) and
`tertiary` is for icons and large bold text. On light surfaces neither is dark
enough for body text. `test/core/theme/app_theme_test.dart` checks the contrast.

## Search

`ayahs_fts` is a contentless FTS5 table over the normalized ayah text and surah
name. `ArabicNormalizer` is applied to the text and to the query, and
`buildFtsPrefixQuery` quotes every word, so user input cannot break the query.

The index is built from the **imla'i** text. Uthmani spelling differs from what
people type (`ٱلْعَـٰلَمِينَ` / `العالمين`), and removing diacritics does not fix that.

`QuranDao.importQuran` is the only writer of Quran text; it refills the index
in the same transaction.

## Changing the database

1. Edit a file in `core/database/tables/`.
2. Run `dart run build_runner build`.
3. After the first release, also raise `schemaVersion` and add an `onUpgrade`
   step.

SQLite ships with the `sqlite3` package (FTS5 included), which downloads a
prebuilt library **at build time**. `sqlite3_flutter_libs` is obsolete; do not
add it.

## Content and assets

File formats and locations are in [assets/ASSETS_README.md](assets/ASSETS_README.md).
`ContentSeeder.seedPending()` imports each bundled file once per version.
Imports update rows in place, so bookmarks and favourites survive.

Only `cities.json` is bundled so far. It is imported on its own, with
`seed(ContentDataset.cities)`, when a prayer screen first needs a city. Phase 2B
adds the other files, calls `seedPending()` and decides what the first launch
shows meanwhile.

## Prayer times

`PrayerCalendar` answers "which prayer is it, and how long until the next" for any
instant. Screens ask it on every tick, so midnight needs no special handling.

- Times are on the clock of the chosen **city** (`Cities.timeZone`), not of the
  phone. A GPS location has no zone and uses the phone's clock.
- Governments change daylight saving rules. The rules ship inside the `timezone`
  package, so run `flutter pub upgrade timezone` before each release.
- A city brings its country's usual calculation method. This is a starting point:
  `test/features/prayer_times_test.dart` compares seven cities with an independent
  source, and users can correct any prayer by up to 30 minutes.

## Native Android contract

`AdhanSchedulerService` talks to Kotlin over the `com.sakina/adhan` channel.
Kotlin has to store the payload itself: after a reboot it re-arms the alarms
without Flutter.

| Method | Arguments | Returns |
|---|---|---|
| `scheduleAlarms` | `alarms: [{slot, label, timeMillis}]`, `muadhinId`, `preAdhanMinutes?` | – |
| `cancelSchedule`, `scheduleSingleTest`, `scheduleTestPreAdhanReminder`, `openLocationSettings` | – | – |
| `getCurrentLocation` | – | `{latitude, longitude, countryCode?, label?}` |
| `askNotificationAndExactAlarmPermissions` | – | `{notifications, exactAlarms, fullScreenIntent}` |
| `requestBatteryExemption` | – | `bool` |
| `setKeepScreenOn` | `enabled` | – |

Use the error code `PERMISSION_DENIED` for a refused permission.

## Known gaps

- **Adhan switches** are stored but nothing rings yet: that needs the native side
  (Phase 2A).
- **The Hijri day** changes at midnight, not at sunset.
- **Hijri dates** follow Umm al-Qura (1400–1500 AH). Countries that sight the
  moon locally can differ by a day; the user corrects that with the offset
  setting.

## Contracts waiting for an implementation

`AudioServiceContract`, `BackupServiceContract`, `ShareServiceContract`,
`HomeWidgetContract` (all in `core/services/`) and `CompassService` (in
`features/qibla/domain/`).
