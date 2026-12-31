# Content file formats

Files go in `assets/data/` as UTF-8 JSON. The app imports each one into its
database once. After changing a bundled file, raise its version in
`lib/core/database/seed/content_dataset.dart`, or installed apps keep the old
content.

Never reuse an id for different content: favourites and progress point at it.

## Rules for Quran text

Both Quran files are made by `scripts/build_quran_assets.py` from the data of the King
Fahd Complex. Change the script, never the files.

- Take it from a verified source: the King Fahd Complex (KFGQPC) or Tanzil.
  Check the licence before publishing the file.
- Never type, correct or generate an ayah by hand, in any file.
- In adhkar and duas, point at a passage with `quranRef` instead of its text.

## `quran.json`

114 surahs and 6,236 ayahs, both in Mushaf order.

```json
{
  "surahs": [
    {"id": 1, "nameAr": "…", "nameEn": "…", "revelationType": "meccan",
     "ayahCount": 7, "startPage": 1}
  ],
  "ayahs": [
    {"surahId": 1, "ayahNumber": 1, "pageNumber": 1, "juzNumber": 1,
     "hizbNumber": 1, "textUthmani": "…", "textImlaei": "…"}
  ]
}
```

| Field | Meaning |
|---|---|
| `revelationType` | `meccan` or `medinan` |
| `pageNumber` | Page of the 604-page Madani Mushaf |
| `hizbNumber` | 1 to 60 (hizb, not quarter) |
| `textUthmani` | What the reader shows. Optional: a newline before every word that begins a line of the printed page, also before the first word where it does. Without them, pages show flowing text |
| `textImlaei` | Optional, strongly recommended: modern spelling, used only for search |

Without `textImlaei`, search text is derived from the Uthmani spelling. That finds
most words, but not all.

The import stops with a message that names the place if a surah has the wrong
number of ayahs, ayah numbers skip, pages go backwards, or a field is missing. A
file with fewer than 114 surahs is accepted for testing, and the reader says that
it is incomplete.

## `tafsir_muyassar.json`

```json
{
  "sourceId": "muyassar",
  "entries": [{"surahId": 1, "ayahNumber": 1, "textContent": "…"}]
}
```

`muyassar` is the bundled tafsir. A file with any other `sourceId` is an **additional
tafsir**: never bundled, but added on the phone under الإعدادات ← التفاسير الإضافية.

```json
{
  "sourceId": "my_tafsir",
  "nameAr": "…",
  "entries": [{"surahId": 1, "ayahNumber": 1, "textContent": "…"}]
}
```

- `sourceId`: 2 to 31 lowercase letters, digits and `_`, beginning with a letter.
- `nameAr` is what the app shows. Without it the `sourceId` appears.
- `entries` must have all 6,236 ayahs, each once and none empty. Otherwise nothing
  is imported.
- For a passage that explains several ayahs, repeat its text for each of them. The
  app stores it once and shows which ayahs it covers.

## `adhkar.json` and `extra_adhkar.json`

Items appear in file order. The app opens `morning` and `evening` by their slug.

```json
{"categories": [
  {"id": 1, "slug": "morning", "titleAr": "أذكار الصباح", "items": [
    {"id": 101, "titleAr": "آية الكرسي (البقرة ٢٥٥)", "repeat": 1,
     "quranRef": {"surahId": 2, "startAyah": 255, "endAyah": 255}},
    {"id": 105, "textAr": "…", "repeat": 3, "reference": "…"}
  ]}
]}
```

Each item has either `textAr` or `quranRef`. `titleAr` and `reference` are
optional, but a `quranRef` item should have a `titleAr`.

`extra_adhkar.json` adds to the built-in list. Use ids from 10000 up. To add to an
existing category, repeat its `id` and `slug`.

## `duas.json` and `extra_duas.json`

```json
{"items": [
  {"id": 101, "category": "أدعية يومية", "textAr": "…", "reference": "…"}
]}
```

`titleAr` and `quranRef` work as in adhkar. Use ids from 10000 up in
`extra_duas.json`.

## `fiqh.json`

```json
{"items": [{"id": 101, "category": "…", "title": "…", "content": "…"}]}
```

## `cities.json`

`timeZone` is an IANA name and `calcMethod` a `CalcMethod` key. `regionAr` is
optional, for a governorate with another name than its city.

```json
{"items": [
  {"id": 5, "nameAr": "بنها", "regionAr": "القليوبية", "countryCode": "EG",
   "countryNameAr": "مصر", "latitude": 30.4591, "longitude": 31.1786,
   "timeZone": "Africa/Cairo", "calcMethod": "egyptian"}
]}
```
