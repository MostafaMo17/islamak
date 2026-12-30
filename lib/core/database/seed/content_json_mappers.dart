import 'package:drift/drift.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/utils/arabic_normalizer.dart';

/// JSON to rows, in the formats documented in `assets/ASSETS_README.md`.
/// Unknown enum keys and missing fields throw, so a bad file is never half read.
typedef Json = Map<String, Object?>;

List<Json> _list(Json json, String key) =>
    (json[key]! as List<Object?>).cast<Json>();

T _enumByKey<T extends StoredEnum>(List<T> values, Object? key) =>
    values.firstWhere(
      (value) => value.key == key,
      orElse: () => throw FormatException('Unknown $T key: $key'),
    );

({List<SurahsCompanion> surahs, List<AyahsCompanion> ayahs}) quranFromJson(
  Json json,
) {
  final surahs = <SurahsCompanion>[];
  final ayahs = <AyahsCompanion>[];
  for (final surah in _list(json, 'surahs')) {
    final surahId = surah['id']! as int;
    final nameAr = surah['name_ar']! as String;
    final surahAyahs = _list(surah, 'ayahs');
    surahs.add(
      SurahsCompanion.insert(
        id: Value(surahId),
        nameAr: nameAr,
        nameNormalized: ArabicNormalizer.normalize(nameAr),
        nameEn: surah['name_en']! as String,
        revelationType: _enumByKey(
          RevelationType.values,
          surah['revelation_type'],
        ),
        ayahCount: surahAyahs.length,
        startPage: surahAyahs.first['page']! as int,
      ),
    );
    for (final ayah in surahAyahs) {
      ayahs.add(
        AyahsCompanion.insert(
          id: Value(ayah['id']! as int),
          surahId: surahId,
          ayahNumber: ayah['number']! as int,
          pageNumber: ayah['page']! as int,
          juzNumber: ayah['juz']! as int,
          hizbNumber: ayah['hizb']! as int,
          textUthmani: ayah['text_uthmani']! as String,
          textNormalized: ArabicNormalizer.normalize(
            ayah['text_imlaei']! as String,
          ),
        ),
      );
    }
  }
  return (surahs: surahs, ayahs: ayahs);
}

({String sourceId, List<TafsirEntriesCompanion> entries}) tafsirFromJson(
  Json json,
) {
  final sourceId = json['source_id']! as String;
  return (
    sourceId: sourceId,
    entries: [
      for (final entry in _list(json, 'entries'))
        TafsirEntriesCompanion.insert(
          sourceId: sourceId,
          ayahId: entry['ayah_id']! as int,
          textContent: entry['text']! as String,
          textNormalized: ArabicNormalizer.normalize(entry['text']! as String),
        ),
    ],
  );
}

({List<AdhkarCategoriesCompanion> categories, List<AdhkarItemsCompanion> items})
adhkarFromJson(Json json) {
  final categories = <AdhkarCategoriesCompanion>[];
  final items = <AdhkarItemsCompanion>[];
  for (final (index, category) in _list(json, 'categories').indexed) {
    final categoryId = category['id']! as int;
    categories.add(
      AdhkarCategoriesCompanion.insert(
        id: Value(categoryId),
        slug: category['slug']! as String,
        titleAr: category['title_ar']! as String,
        sortOrder: index,
      ),
    );
    for (final (itemIndex, item) in _list(category, 'items').indexed) {
      items.add(
        AdhkarItemsCompanion.insert(
          id: Value(item['id']! as int),
          categoryId: categoryId,
          textAr: item['text_ar']! as String,
          reference: Value(item['reference'] as String?),
          repeatTarget: Value(item['repeat']! as int),
          sortOrder: itemIndex,
        ),
      );
    }
  }
  return (categories: categories, items: items);
}

List<DuasCompanion> duasFromJson(Json json) => [
  for (final item in _list(json, 'items'))
    DuasCompanion.insert(
      id: Value(item['id']! as int),
      category: item['category']! as String,
      textAr: item['text_ar']! as String,
      reference: Value(item['reference'] as String?),
    ),
];

List<FiqhEntriesCompanion> fiqhFromJson(Json json) => [
  for (final item in _list(json, 'items'))
    FiqhEntriesCompanion.insert(
      id: Value(item['id']! as int),
      category: item['category']! as String,
      title: item['title']! as String,
      content: item['content']! as String,
    ),
];

List<CitiesCompanion> citiesFromJson(Json json) => [
  for (final item in _list(json, 'items'))
    CitiesCompanion.insert(
      id: Value(item['id']! as int),
      nameAr: item['name_ar']! as String,
      regionAr: Value(item['region_ar'] as String?),
      nameNormalized: ArabicNormalizer.normalize(
        '${item['name_ar']!} ${item['region_ar'] ?? ''}',
      ),
      countryCode: item['country_code']! as String,
      countryNameAr: item['country_name_ar']! as String,
      latitude: (item['latitude']! as num).toDouble(),
      longitude: (item['longitude']! as num).toDouble(),
      timeZone: item['time_zone']! as String,
      defaultCalcMethod: _enumByKey(CalcMethod.values, item['calc_method']),
    ),
];
