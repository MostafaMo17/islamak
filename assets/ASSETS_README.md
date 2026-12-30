# Assets

Nothing here is declared in `pubspec.yaml` yet, because declaring a missing file
breaks the build. Add the file first, then its declaration.

## Fonts: `assets/fonts/`

| File | Family (must match `AppTypography`) |
|---|---|
| `IBMPlexSansArabic-Regular.ttf` (400), `-Medium` (500), `-SemiBold` (600) | `IBMPlexSansArabic` |
| `UthmanicHafs.ttf` | `UthmanicHafs` |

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
    - family: UthmanicHafs
      fonts:
        - asset: assets/fonts/UthmanicHafs.ttf
```

## Content: `assets/data/`

```yaml
flutter:
  assets:
    - assets/data/
```

Paths are in `AssetPaths`. After changing a file, raise its version in
`ContentDataset`, or installed apps keep the old content. Ids must never be
reused for different content: bookmarks, favourites and progress point at them.

Take Quran text from a verified source (for example Tanzil or the King Fahd
Complex), check its licence, and never edit it by hand.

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

`cities.json`. `calc_method` is a `CalcMethod` key, such as `egyptian`.

```json
{"items": [{"id": 1, "name_ar": "", "country_code": "EG", "country_name_ar": "",
            "latitude": 0.0, "longitude": 0.0, "calc_method": "egyptian"}]}
```

## Adhan audio

Adhan sounds go in `android/app/src/main/res/raw/` (lowercase names), not here:
the native alarm plays them while Flutter is not running. `assets/audio/` is for
sounds played inside the app.
