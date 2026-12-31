# Assets

## Sources

`python scripts/build_quran_assets.py` downloads these, checks them and writes the
files. It stops without writing anything if a single check fails.

| File | Source | Licence |
|---|---|---|
| `assets/data/quran.json` | King Fahd Complex, [Hafs 3.0](https://qurancomplex.gov.sa/quran-developer-platform): text, modern spelling, pages and printed lines | Published for developers |
| (Makki or Madani, juz and hizb in it) | [Tanzil metadata](https://tanzil.net/res/text/metadata/quran-data.xml) | CC BY |
| `assets/data/tafsir_muyassar.json` | King Fahd Complex, [Tafsir Muyassar 3.0](https://qurancomplex.gov.sa/quran-developer-platform) | Published for developers |
| `assets/fonts/UthmanicHafs.ttf` | From the same Hafs 3.0 archive | [Free, unmodified](fonts/UthmanicHafs-LICENSE.txt) |
| `assets/fonts/IBMPlexSansArabic-*.ttf` | [Google Fonts](https://github.com/google/fonts/tree/main/ofl/ibmplexsansarabic) | [OFL 1.1](fonts/IBMPlexSansArabic-OFL.txt) |
| `res/raw/*.mp3` | See [AUDIO_SOURCES.md](AUDIO_SOURCES.md) | CC BY 3.0 and CC0 |

What the script checks:

- Both archives have the SHA-256 that the King Fahd Complex publishes.
- 114 surahs, 6,236 ayahs, 604 pages, 30 juz, 60 hizbs, 6,236 tafsir entries.
- The letters of every ayah equal those of the independent Tanzil text.
- Every word and every line break of the official Word document agrees with the line
  numbers of the official database: 15 lines a page, 8 on the first two.
- Juz and hizb follow the marks printed in the text.

The pages follow the edition the Complex publishes now. About 25 of them begin an
ayah or a few away from the older edition that Tanzil and many apps use.

## Still to add

Optional. See [Adhan sounds](#adhan-sounds-androidappsrcmainresraw).

| File | Until then |
|---|---|
| `adhan_abdelbasset.mp3`, `adhan_refaat.mp3`, `adhan_afasy.mp3`, `adhan_makkah.mp3` | The bundled adhan, or a sound picked on the phone. No recording of these voices with a clear permission to distribute was found |
| `pre_adhan_reminder.mp3` | The phone's notification sound |

Instead of a file, a voice can get a `downloadUrl` in `lib/core/constants/adhan_voices.dart`.
Check the licence at the source first, and write it into `licenseNote`.

## Images: `assets/images/`

| File | What it is |
|---|---|
| `dedication_photo.jpg` | Portrait on the dedication screens. The only image in the APK |
| `app_icon.png` | Launcher icon, 1024x1024, square and opaque. Android rounds it |
| `app_icon_foreground.png` | The emblem alone, transparent, for the adaptive icon |
| `app_icon.svg` | Vector source of the icon |

To change the icon, replace both PNG files and run
`dart run flutter_launcher_icons`. Launchers crop the foreground to the middle two
thirds, so keep the emblem inside a centred circle of 620 px. The background colour
is set in `pubspec.yaml`.

To replace `dedication_photo.jpg`:

- Portrait 4:5 (about 800x1000 px) or square 1:1 (about 800x800 px). The arch is
  about 4:5: a slightly taller photo loses a little at the bottom, a square one
  loses some at the sides.
- Face centred, in the upper-middle third. The frame keeps the top of the photo
  and rounds off its upper corners, so leave some space above the head.
- JPEG, under 300 KB, longest side at most 1000 px.

If the photo cannot be read, the app draws a crescent in its place. To remove the
photo, also remove its line from `pubspec.yaml`. The path and
all dedication texts are in `AppConstants`.

## Fonts: `assets/fonts/`

The families in `pubspec.yaml` must match `AppTypography`. `UthmanicHafs` and the text
belong together: another Quran font may lack some of its signs.

## Content: `assets/data/`

The folder is declared as a whole: drop a file in and rebuild. Formats are in
[DATA_SCHEMA.md](DATA_SCHEMA.md).

| File | Status |
|---|---|
| `quran.json`, `tafsir_muyassar.json` | Included, made by the script above |
| `cities.json` | Included: 78 cities |
| `reciters.json` | Included: 12 recitations from mp3quran.net, with the size of each surah |
| `adhkar.json`, `duas.json`, `fiqh.json` | Included starter content, to be reviewed |
| `extra_adhkar.json`, `extra_duas.json` | Optional additions |

## Adhan sounds: `android/app/src/main/res/raw/`

The adhan rings while Flutter is not running, so its sounds are Android resources
and not Flutter assets. `scripts/fetch_adhan_voices.ps1` checks a recording, converts
it and puts it here; nothing else has to be declared:

```powershell
.\scripts\fetch_adhan_voices.ps1 -Voice refaat -File D:\refaat.mp3 -License "..." -Source "https://..."
```

| File | Voice in the app | |
|---|---|---|
| `adhan_abdelbasset.mp3` | الشيخ عبد الباسط عبد الصمد | No free recording found |
| `adhan_afasy.mp3` | الشيخ مشاري راشد العفاسي | No free recording found |
| `adhan_nakshabandi.mp3` | الشيخ سيد النقشبندي | No free recording found |
| `adhan_refaat.mp3` | الشيخ محمد رفعت | No free recording found |
| `adhan_makkah.mp3` | أذان الحرم المكي | Included |
| `adhan_aaqib.mp3` | القارئ عاقب عزيز | Included |
| `pre_adhan_reminder.mp3` | The reminder before the adhan | Included |

- New users start with the first voice of this table that has its file.
- Only recordings you are allowed to distribute. This repository is public.

Every file is optional. Voices without one wait in a closed list on the adhan screen,
where the user can add a link. If the chosen one is missing, the adhan uses another
voice that has a file, or else the alarm sound of the phone. A sound the user picks
from the phone is copied into the app's own storage and needs nothing here.
