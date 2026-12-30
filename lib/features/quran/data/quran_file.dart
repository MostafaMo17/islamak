import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/constants/quran_ref.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/utils/arabic_normalizer.dart';

/// The files described in `assets/DATA_SCHEMA.md`, checked and turned into rows.
/// Anything unexpected throws a [FormatException] that names the place, so a
/// damaged file is never half imported. Runs on a background isolate.
sealed class QuranFile {
  const QuranFile();

  /// Recognises both kinds of file by their contents.
  factory QuranFile.parse(String source) {
    final Object? json = jsonDecode(source);
    if (json is Map<String, Object?>) {
      try {
        if (json.containsKey('ayahs')) return QuranTextFile._fromJson(json);
        if (json.containsKey('entries')) return TafsirFile._fromJson(json);
      } on TypeError {
        throw const FormatException('حقل ناقص أو من نوع خاطئ');
      }
    }
    throw const FormatException('ليس ملف مصحف ولا ملف تفسير');
  }
}

final class QuranTextFile extends QuranFile {
  const QuranTextFile._(this.surahs, this.ayahs);

  factory QuranTextFile._fromJson(Map<String, Object?> json) {
    final ayahsBySurah = <int, List<Map<String, Object?>>>{};
    for (final ayah in _objects(json['ayahs'])) {
      ayahsBySurah.putIfAbsent(ayah['surahId']! as int, () => []).add(ayah);
    }

    final surahs = <SurahsCompanion>[];
    final ayahs = <AyahsCompanion>[];
    var previousSurah = 0;
    var previousPage = 1;
    for (final surah in _objects(json['surahs'])) {
      final id = surah['id']! as int;
      _check(id > previousSurah && id <= 114, 'ترتيب السور عند $id');
      previousSurah = id;

      final own = ayahsBySurah.remove(id) ?? const [];
      _check(own.isNotEmpty, 'سورة $id بلا آيات');
      _check(
        own.length == surah['ayahCount'],
        'سورة $id: ${own.length} آية بدل ${surah['ayahCount']}',
      );
      _check(
        own.first['pageNumber'] == surah['startPage'],
        'سورة $id: صفحة البداية',
      );
      for (final (index, ayah) in own.indexed) {
        final number = ayah['ayahNumber']! as int;
        final page = ayah['pageNumber']! as int;
        final juz = ayah['juzNumber']! as int;
        final hizb = ayah['hizbNumber']! as int;
        final uthmani = ayah['textUthmani']! as String;
        final imlaei = ayah['textImlaei'] as String?;
        final place = '$id:$number';
        _check(number == index + 1, 'ترتيب الآيات عند $place');
        _check(
          page >= previousPage && page <= AppConstants.totalMushafPages,
          'رقم الصفحة عند $place',
        );
        _check(juz >= 1 && juz <= 30, 'رقم الجزء عند $place');
        _check(hizb >= 1 && hizb <= 60, 'رقم الحزب عند $place');
        _check(uthmani.trim().isNotEmpty, 'نص فارغ عند $place');
        previousPage = page;
        ayahs.add(
          AyahsCompanion.insert(
            id: Value(ayahIdOf(id, number)),
            surahId: id,
            ayahNumber: number,
            pageNumber: page,
            juzNumber: juz,
            hizbNumber: hizb,
            textUthmani: uthmani,
            textNormalized: imlaei == null
                ? ArabicNormalizer.normalizeUthmani(uthmani)
                : ArabicNormalizer.normalize(imlaei),
          ),
        );
      }

      final nameAr = surah['nameAr']! as String;
      final revelation = RevelationType.values.where(
        (type) => type.key == surah['revelationType'],
      );
      _check(revelation.isNotEmpty, 'سورة $id: مكية أو مدنية');
      surahs.add(
        SurahsCompanion.insert(
          id: Value(id),
          nameAr: nameAr,
          nameNormalized: ArabicNormalizer.normalize(nameAr),
          nameEn: surah['nameEn']! as String,
          revelationType: revelation.single,
          ayahCount: own.length,
          startPage: surah['startPage']! as int,
        ),
      );
    }
    _check(ayahsBySurah.isEmpty, 'آيات بلا سورة: ${ayahsBySurah.keys}');
    _check(ayahs.isNotEmpty, 'الملف فارغ');
    return QuranTextFile._(surahs, ayahs);
  }

  final List<SurahsCompanion> surahs;
  final List<AyahsCompanion> ayahs;
}

final class TafsirFile extends QuranFile {
  const TafsirFile._(this.sourceId, this.entries);

  factory TafsirFile._fromJson(Map<String, Object?> json) {
    final sourceId = json['sourceId']! as String;
    final entries = <int, TafsirEntriesCompanion>{};
    for (final entry in _objects(json['entries'])) {
      final id = ayahIdOf(
        entry['surahId']! as int,
        entry['ayahNumber']! as int,
      );
      final text = entry['textContent']! as String;
      _check(!entries.containsKey(id), 'تفسير مكرر للآية $id');
      entries[id] = TafsirEntriesCompanion.insert(
        sourceId: sourceId,
        ayahId: id,
        textContent: text,
        textNormalized: ArabicNormalizer.normalize(text),
      );
    }
    _check(entries.isNotEmpty, 'الملف فارغ');
    return TafsirFile._(sourceId, entries.values.toList());
  }

  final String sourceId;
  final List<TafsirEntriesCompanion> entries;
}

Iterable<Map<String, Object?>> _objects(Object? list) =>
    (list! as List<Object?>).cast<Map<String, Object?>>();

void _check(bool isValid, String problem) {
  if (!isValid) throw FormatException(problem);
}
