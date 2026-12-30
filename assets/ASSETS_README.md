# Assets

`pubspec.yaml` declares the dedication photo and `assets/data/`. Declaring a
missing file breaks the build, so for fonts and audio add the files first, then
their declaration.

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

Until then the app uses the phone's own Arabic fonts.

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
| `quran.json` | **Needed**: verified Quran text |
| `tafsir_muyassar.json` | **Needed**: Tafsir Muyassar |
| `cities.json` | Included: 78 cities |
| `adhkar.json`, `duas.json`, `fiqh.json` | Included starter content, to be reviewed |
| `extra_adhkar.json`, `extra_duas.json` | Optional additions |

## Adhan audio: `assets/audio/`

One `.mp3` per muadhin: `abdelbasset.mp3`, `afasy.mp3`, `nakshabandi.mp3`. Declare the
folder once it has files:

```yaml
flutter:
  assets:
    - assets/audio/
```

The native alarm cannot wait for Flutter, so it plays its own copies from
`android/app/src/main/res/raw/`, named `adhan_abdelbasset.mp3` and so on. See
[docs/ANDROID_NATIVE_SETUP.md](../docs/ANDROID_NATIVE_SETUP.md).
