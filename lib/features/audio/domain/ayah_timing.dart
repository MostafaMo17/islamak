import 'dart:convert';

/// Where one ayah is in the recording of its surah, in milliseconds.
final class AyahTiming {
  const AyahTiming(this.ayah, this.start, this.end);

  final int ayah;
  final int start;
  final int end;
}

/// Reads the answer of the mp3quran API, `{"data": {"ayahs": [[1, 2980, 4790]]}}`.
///
/// Returns an empty list unless every one of the [ayahCount] ayahs is there, in
/// order: a gap would highlight and repeat the wrong ayah.
List<AyahTiming> parseAyahTimings(String source, {required int ayahCount}) {
  try {
    final json = jsonDecode(source) as Map<String, Object?>;
    final rows = (json['data']! as Map<String, Object?>)['ayahs']! as List;
    final timings = [
      for (final row in rows.cast<List<Object?>>())
        // 0 is what comes before the first ayah. Some recordings also count the
        // closing words of the reciter as one ayah more.
        if (row[0]! as int > 0 && row[0]! as int <= ayahCount)
          AyahTiming(row[0]! as int, row[1]! as int, row[2]! as int),
    ];
    if (timings.length != ayahCount) return const [];
    for (final (index, timing) in timings.indexed) {
      if (timing.ayah != index + 1 || timing.end <= timing.start) {
        return const [];
      }
      if (index > 0 && timing.start < timings[index - 1].start) return const [];
    }
    return timings;
  } on Object {
    return const [];
  }
}
