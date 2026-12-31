import 'dart:convert';

import 'package:sakina/core/constants/ayah_counts.dart';

/// Reads one file of a `TafsirOffer`, `[{"surah", "ayah", "text"}, …]`.
/// Returns the text of every ayah in order, or throws a [FormatException] when one
/// is missing, empty or in the wrong place.
List<String> parseTafsirSurah(({int surahId, String json}) file) {
  final surahId = file.surahId;
  final json = jsonDecode(file.json);
  if (json case final List<Object?> ayahs
      when ayahs.length == ayahCounts[surahId - 1]) {
    return [
      for (final (index, ayah) in ayahs.indexed)
        if (ayah
            case {
              'surah': final int surah,
              'ayah': final int number,
              'text': final String text,
            }
            when surah == surahId && number == index + 1 && text.trim() != '')
          _withOrnateBrackets(text)
        else
          throw FormatException('الآية $surahId:${index + 1}'),
    ];
  }
  throw FormatException('سورة $surahId غير كاملة');
}

final RegExp _numbers = RegExp(r'\{([\d\sـ,،-]+)\}');
final RegExp _quote = RegExp(r'\{([^{}]*)\}');

/// The files write `{12}` for an ayah number and `{…}` around words of the Quran.
/// Only the brackets change, never a word.
String _withOrnateBrackets(String text) => text
    .replaceAllMapped(_numbers, (match) => '[${match[1]}]')
    .replaceAllMapped(_quote, (match) => '﴿${match[1]}﴾');
