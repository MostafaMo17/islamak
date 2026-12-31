# Architecture of إسلامك (Islamak)

Offline-first Islamic app for Android. Arabic only, right to left. No servers of its
own and no Firebase. It uses the internet only when the user asks for a download or a
recitation.

## Layers

```text
lib/
├── main.dart     loads preferences, then runs App
├── app.dart      MaterialApp.router: locale, themes, font scale
├── core/         infrastructure with no feature knowledge
│   ├── constants/  app name, dedication, shared enums, QuranRef, juz pages
│   ├── error/      Result<T>, AppFailure
│   ├── theme/      colours, typography, motion, Mushaf and share card colours
│   ├── router/     routes, redirects, tab shell, full-screen reading
│   ├── database/   Drift tables, FTS5 index, DAOs, JSON import (seed/)
│   ├── storage/    PreferencesService, its keys, data revision
│   ├── services/   native channel, adhan, backup, sharing, files, haptics
│   └── utils/      Arabic normalizer, Hijri dates, time formatting, clock
├── shared/       UI used by several features; no feature knowledge
└── features/     one folder per vertical slice
```

| Feature | Owns |
|---|---|
| `onboarding` | City and muadhin on the first launch |
| `home` | Next prayer, last page, shortcuts for the time of day |
| `quran` | Import, reader, tafsir, bookmarks, search |
| `prayer_times` | Calculation, cities, GPS, timeline, adhan screen and schedule, optional reminders, Islamic occasions |
| `qibla` | Bearing and live compass dial |
| `adhkar` | Adhkar, duas and tasbih |
| `audio` | Listening: reciters, player, repeating, downloads |
| `khatmah` | Daily reading plan |
| `tracker` | Ticking off prayers, adhkar and the daily wird |
| `fiqh` | Simplified fiqh entries |
| `sadaqah` | Dedication screens and duas for the deceased |
| `share_card` | Text as an image |
| `settings` | Settings, battery guide, backup |
| `zad` | Index of the fourth tab |

Inside a feature:

| Folder | Holds | May import |
|---|---|---|
| `domain/` | models, repository interfaces | plain Dart, `core/constants`, `core/error` |
| `data/` | implementations (Drift, `adhan`) | `domain/`, `core/` |
| `application/` | Riverpod providers and controllers | `domain/`, `data/`, `core/`, other features' barrels |
| `presentation/` | screens and widgets | `application/`, `domain/`, `core/`, `shared/`, other features' barrels |

Leave out folders a feature does not need. `sadaqah` has no `application/`: its
content is constant, so its screens read `data/` directly.

## Import rules

`test/architecture/import_boundaries_test.dart` fails when one is broken.

1. A feature reaches another feature only through its barrel,
   `features/<name>/<name>.dart`. Export the minimum, with `show`.
2. `core/` and `shared/` never import a feature. The one exception is
   `core/router/`, which imports barrels.
3. `domain/` never imports Flutter, Riverpod, Drift, `data/` or `presentation/`.
4. No networking packages. `DownloadService` in `core/services/` is the only code that
   opens connections; the native recitation player streams by itself.
5. Always `package:sakina/...` imports: the internal package name was kept when
   the app was renamed. Import Material from
   `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`:
   go_router and Riverpod use `material_ui`, and the two `MaterialApp`s are
   different types.

## Data flow

```text
Widget ─ref.watch→ provider/controller → repository interface → Drift DAO → SQLite
Widget ─ref.read(controller.notifier).action()→ write → stream emits → Widget
```

- **SQLite** holds content and anything that grows. **PreferencesService** holds
  small settings; a new key must be added to `PreferenceKeys.types`, or it cannot
  be stored or backed up.
- **Enums** are stored by `StoredEnum.key`, never by name or index.
- **User data refers to content by id, without foreign keys**, so that a backup can
  be restored before the content has been imported.
- **Counters** (tasbih, adhkar) count in memory first and write each tap right
  after, so the vibration never waits for the disk.
- **Time:** read it through `clockProvider`. For anything that changes on screen,
  use `TickingBuilder`: it owns the timer and stops it while hidden or in the
  background. Use `todayProvider` for data that belongs to a day.
- Operations that can fail in normal use return `Result<T>`. A missing native
  implementation is `Err(unsupported)`, never an exception.

## Launch

The router starts at `/dedication` unless the user turned it off in settings, and
moves on to `/home`. It then redirects first-time users to `/onboarding`.

## Theme

Widgets take colours from `Theme.of(context).colorScheme`, never from `AppColors`.
Gold has two roles: `secondary` is decorative (rings, hairlines) and `tertiary` is
for icons and large bold text. On light surfaces neither is dark enough for body
text. `test/core/theme/app_theme_test.dart` checks the contrast.

`LapisCard` is the one strong surface: at most one per screen. It brings the dark theme
with it, so read colours from a context below it.

Do not put a middle dot next to Arabic digits: it looks like a zero.

## Content

Formats are in [assets/DATA_SCHEMA.md](assets/DATA_SCHEMA.md). Each bundled file is
imported when a screen first needs it, once per version (`ContentDataset`), and
updates rows in place, so favourites survive.

**No ayah is ever typed.** `scripts/build_quran_assets.py` makes `quran.json` and
`tafsir_muyassar.json` from the official files of the King Fahd Complex. Adhkar and
duas point at passages with `QuranRef`, and `QuranPassageText` shows the imported text.
Most tests use the synthetic text in `test/fixtures/`;
`test/features/quran/bundled_content_test.dart` checks the real files.

`App` starts the import of the Quran at launch, behind the dedication screen. It runs
once per `ContentDataset` version, and again if ayahs are missing.

`QuranContentImporter` is the only way Quran text and tafsir get in. It checks the
whole file on a background isolate first, then replaces everything in one
transaction, together with the search index.

An ayah id is `surahId * 1000 + ayahNumber` (`ayahIdOf`) everywhere, whatever file
the text came from.

## Mushaf pages

The stored text has a newline before every word that begins a line of the printed
Madani Mushaf. `Ayah.textUthmani` is the text without them, `Ayah.printedText` with
them, and `printedLinesOf` turns a page into its 15 lines. `PrintedText` stretches or
condenses each line to the same width, so a whole page fits the screen. With "أسطر
المصحف المطبوع" off, or without line data, the page flows in the chosen size instead.

The end of an ayah is `ayahMark` (U+06DD and the number), which only the Quran font
draws well. `copyText` turns it into `﴿١﴾`.

## Search

`ayahs_fts` is a contentless FTS5 table over the normalized ayah text and surah
name. `ArabicNormalizer` is applied to the text and to the query, and
`buildFtsPrefixQuery` quotes every word, so user input cannot break the query.

People type the modern spelling, which differs from the Uthmani one (`ٱلْعَـٰلَمِينَ` /
`العالمين`). The index is built from `textImlaei` when the file has it; otherwise
`normalizeUthmani` derives the common forms.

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

## Backup

`JsonBackupService` exports preferences and user tables as versioned JSON. Restoring
validates the whole file, replaces the tables in one transaction, then the
preferences, and bumps `dataRevisionProvider` so that everything held in memory
reloads. Raise `schemaVersion` when the format changes, and keep reading old
versions.

## Changing the database

1. Edit a file in `core/database/tables/`.
2. Run `dart run build_runner build`.
3. Raise `AppDatabase.schemaVersion` and add an `onUpgrade` step that only adds.
4. `test/core/database/migration_test.dart` updates the real schema of 1.1.0
   (`test/fixtures/schema_v1.sql`, never change it) and compares the result with a
   new database. For a new user table, also extend `JsonBackupService`.

SQLite ships with the `sqlite3` package (FTS5 included), which downloads a prebuilt
library **at build time**. `sqlite3_flutter_libs` is obsolete; do not add it.

## Native side

[docs/ANDROID_NATIVE_SETUP.md](docs/ANDROID_NATIVE_SETUP.md) describes the Kotlin.
On the Dart side:

- All method calls go through `NativeChannel` in `core/services/`.
- `adhanScheduleSyncProvider`, kept alive by `App`, sends the next 14 days to Android
  on launch, on return, and half a second after the last change to the location,
  the calculation or the adhan settings. No screen schedules anything itself.
- `reminderSyncProvider` sends the optional reminders (`ReminderKind`, all off at
  first) in the same way. A tap brings back a route, which `openedRouteProvider`
  hands to the router.
- `CompassHeadingService` smooths the heading. The sensors run only while the qibla
  screen listens.
- Widget tests replace the whole native side with `FakeAdhanPlatform`.

## Downloads

`DownloadService` accepts only https, also after redirects. It writes to `<file>.part`,
continues after a broken connection, and gives the file its name only once it is
complete and valid. So a file that exists can be trusted.

- **Adhan voices:** the list is the enum `Muadhin` in `core/constants/adhan_voices.dart`.
  Android reports which of them are bundled, by the names of the files in `res/raw/`
  (see `assets/AUDIO_SOURCES.md`). Links come only from the user. `AdhanVoiceLibrary`
  keeps downloads in `adhan_voices/`, where `AdhanVoices.kt` finds them.
- **Recitations:** the list is `assets/data/reciters.json`. `RecitationStore` keeps
  surahs in `recitations/<reciter>/`, each with its ayah timings.

- **Tafsirs:** the list is `TafsirOffer.all`. `TafsirPacksController` fetches one file
  for each surah, checks them, and imports all 6,236 ayahs in one transaction. The
  bundled Muyassar is never touched.

Never add a link without checking the file and its licence at the source.

## Recitation

`features/audio/` plays one recording per surah. The player, `RecitationService.kt`,
knows positions but no ayahs. `RepeatPlan` decides which ayah comes next and sets one
marker at a time: at its position the player jumps back at once, or goes on, and
reports either way. Without complete timings the surah plays as a whole.

## Known gaps

- **Hijri dates** follow Umm al-Qura (1400–1500 AH) and change at midnight, not at
  sunset. Users correct a different local sighting with the offset setting.
