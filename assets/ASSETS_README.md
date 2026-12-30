# Assets

## Still to add

The app runs without these files and says calmly what is missing. Each one is
optional on its own.

| File | Folder | Where to get it | Until then |
|---|---|---|---|
| `quran.json` | `assets/data/` | Text and page data from [Tanzil](https://tanzil.net/download/), or the [King Fahd Complex](https://qurancomplex.gov.sa/) | No Mushaf or Quran search; adhkar show the name of a passage |
| `tafsir_muyassar.json` | `assets/data/` | King Fahd Complex | No tafsir |
| `UthmanicHafs.ttf` | `assets/fonts/` | [King Fahd Complex fonts](https://fonts.qurancomplex.gov.sa/), Hafs | The phone's Arabic font |
| `IBMPlexSansArabic-Regular.ttf`, `-Medium`, `-SemiBold`, `-Bold` | `assets/fonts/` | [Google Fonts](https://fonts.google.com/specimen/IBM+Plex+Sans+Arabic) | The phone's Arabic font |
| `adhan_abdelbasset.mp3`, `adhan_refaat.mp3`, `adhan_afasy.mp3`, `adhan_makkah.mp3` | `android/app/src/main/res/raw/` | Recordings you may distribute | The phone's alarm sound, or a sound picked on the phone |
| `pre_adhan_reminder.mp3` | `android/app/src/main/res/raw/` | Any short, gentle sound you may distribute | The phone's notification sound |

After adding files:

1. **Data and sounds:** nothing to declare. The app imports the data by itself on the
   next start, with a progress bar in the Mushaf.
2. **Fonts:** add the block below to `pubspec.yaml`, after the files. Declaring a
   missing file breaks the build.
3. Push, and run **Build Android APK** on GitHub.

The sources do not offer `quran.json` or `tafsir_muyassar.json` in the format of this
app: their text has to be converted to [DATA_SCHEMA.md](DATA_SCHEMA.md) by a program,
never by hand. The import checks every surah and refuses damaged files. Read the
licence of each source first, because this repository is public.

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

| File | Family (must match `AppTypography`) |
|---|---|
| `IBMPlexSansArabic-Regular.ttf` (400), `-Medium` (500), `-SemiBold` (600), `-Bold` (700) | `IBMPlexSansArabic` |
| `UthmanicHafs.ttf`, from the King Fahd Complex (KFGQPC) | `UthmanicHafs` |

```yaml
flutter:
  fonts:
    - family: IBMPlexSansArabic
      fonts:
        - asset: assets/fonts/IBMPlexSansArabic-Regular.ttf
        - asset: assets/fonts/IBMPlexSansArabic-Medium.ttf
          weight: 500
        - asset: assets/fonts/IBMPlexSansArabic-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/IBMPlexSansArabic-Bold.ttf
          weight: 700
    - family: UthmanicHafs
      fonts:
        - asset: assets/fonts/UthmanicHafs.ttf
```

## Content: `assets/data/`

The folder is declared as a whole: drop a file in and rebuild. Formats are in
[DATA_SCHEMA.md](DATA_SCHEMA.md).

| File | Status |
|---|---|
| `quran.json`, `tafsir_muyassar.json` | To be added |
| `cities.json` | Included: 78 cities |
| `adhkar.json`, `duas.json`, `fiqh.json` | Included starter content, to be reviewed |
| `extra_adhkar.json`, `extra_duas.json` | Optional additions |

## Adhan sounds: `android/app/src/main/res/raw/`

The adhan rings while Flutter is not running, so its sounds are Android resources
and not Flutter assets. Drop a file in and rebuild; nothing has to be declared.

| File | Voice in the app |
|---|---|
| `adhan_abdelbasset.mp3` | الشيخ عبد الباسط عبد الصمد |
| `adhan_refaat.mp3` | الشيخ محمد رفعت |
| `adhan_afasy.mp3` | الشيخ مشاري راشد العفاسي |
| `adhan_makkah.mp3` | أذان الحرم المكي |
| `pre_adhan_reminder.mp3` | Short sound of the reminder before the adhan |

- MP3, mono, 64–96 kbps, under 1.5 MB each (about two to three minutes).
- Names exactly as above: lower case, or the Android build fails.
- Only recordings you are allowed to distribute. This repository is public.

Every file is optional. A voice without a file is marked `أضف الملف أو اختر من جهازك`.
If it is chosen anyway, the adhan uses another voice that has a file, or else the
alarm sound of the phone. A sound the user picks from the phone is copied into the
app's own storage and needs nothing here.
