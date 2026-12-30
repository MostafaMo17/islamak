# Assets

`pubspec.yaml` declares `assets/images/` and `assets/data/cities.json` so far.
Declaring a missing file breaks the build, so for fonts and content add the file
first, then its declaration.

## Images: `assets/images/`

The folder is declared as a whole: drop a file in and rebuild.

| File | What it is |
|---|---|
| `dedication_photo.jpg` | Portrait on the dedication screens |
| `app_icon.png` | Future launcher icon: 1024x1024, lapis `#163244` and gold `#C4A05A`. Not used yet |

To replace `dedication_photo.jpg`:

- Portrait 4:5 (about 800x1000 px) or square 1:1 (about 800x800 px). The arch is
  about 4:5: a slightly taller photo loses a little at the bottom, a square one
  loses some at the sides.
- Face centred, in the upper-middle third. The frame keeps the top of the photo
  and rounds off its upper corners, so leave some space above the head.
- JPEG, under 300 KB, longest side at most 1000 px.

If the file is missing, the app draws a crescent in its place. The path and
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

| File | Status |
|---|---|
| `cities.json` | Included: 78 cities |
| `quran.json` | Needed for Phase 2B |
| `tafsir_muyassar.json` | Needed for Phase 2B |
| `adhkar.json`, `duas.json`, `fiqh.json` | Needed when those screens are built |

Once they are all here, declare the folder in place of the single file:

```yaml
flutter:
  assets:
    - assets/data/
```

Paths are in `AssetPaths`. After changing a file, raise its version in
`ContentDataset`, or installed apps keep the old content. Ids must never be
reused for different content: bookmarks, favourites and progress point at them.

Take the Quran text from the King Fahd Complex (KFGQPC) or Tanzil, check the
licence, and never edit it by hand.

`quran.json`. `text_imlaei` is the modern spelling and feeds the search index;
`text_uthmani` is what the reader shows.

```json
{"surahs": [{"id": 1, "name_ar": "", "name_en": "", "revelation_type": "meccan",
  "ayahs": [{"id": 1, "number": 1, "page": 1, "juz": 1, "hizb": 1,
             "text_uthmani": "", "text_imlaei": ""}]}]}
```

`tafsir_muyassar.json`. `ayah_id` is the global ayah id, 1–6236.

```json
{"source_id": "muyassar", "entries": [{"ayah_id": 1, "text": ""}]}
```

`adhkar.json`. Shown in file order. The app relies on the slugs `morning` and
`evening`.

```json
{"categories": [{"id": 1, "slug": "morning", "title_ar": "",
  "items": [{"id": 1, "text_ar": "", "reference": null, "repeat": 3}]}]}
```

`duas.json`, `fiqh.json`

```json
{"items": [{"id": 1, "category": "", "text_ar": "", "reference": null}]}
{"items": [{"id": 1, "category": "", "title": "", "content": ""}]}
```

`cities.json`. `time_zone` is an IANA name; `calc_method` is a `CalcMethod` key.
`region_ar` is optional, for a governorate with another name than its city. The
picker keeps the order of the file.

```json
{"items": [{"id": 5, "name_ar": "بنها", "region_ar": "القليوبية",
            "country_code": "EG", "country_name_ar": "مصر",
            "latitude": 30.4591, "longitude": 31.1786,
            "time_zone": "Africa/Cairo", "calc_method": "egyptian"}]}
```

## Adhan audio: `assets/audio/`

One `.mp3` per muadhin, with a lowercase name such as `makkah.mp3`. Declare the
folder once it has files:

```yaml
flutter:
  assets:
    - assets/audio/
```

The native alarm has to play these while Flutter is not running. Phase 2A decides
whether it reads them from here or needs copies in
`android/app/src/main/res/raw/`.
