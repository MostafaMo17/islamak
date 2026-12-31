/// One entry of `assets/data/reciters.json`.
final class Reciter {
  const Reciter({
    required this.id,
    required this.nameAr,
    required this.styleAr,
    required this.audioUrl,
    required this.timingsUrl,
    required this.sizesKb,
    required this.source,
  });

  factory Reciter.fromJson(Map<String, Object?> json) => Reciter(
    id: json['id']! as String,
    nameAr: json['nameAr']! as String,
    styleAr: json['styleAr']! as String,
    audioUrl: json['audioUrl']! as String,
    timingsUrl: json['timingsUrl'] as String?,
    sizesKb: (json['sizesKb'] as List<Object?>? ?? const []).cast<int>(),
    source: json['source']! as String,
  );

  /// Also the name of the folder with the downloads.
  final String id;
  final String nameAr;

  /// `مرتل` or `مجود`.
  final String styleAr;

  /// `{surah}` stands for the number and `{surah3}` for it with three digits.
  final String audioUrl;

  /// Where each ayah begins and ends. `null` turns repeating ayahs off.
  final String? timingsUrl;

  /// Size of every surah, or empty when it is not known.
  final List<int> sizesKb;
  final String source;

  Uri audioOf(int surahId) => _fill(audioUrl, surahId);

  Uri? timingsOf(int surahId) => switch (timingsUrl) {
    final url? => _fill(url, surahId),
    null => null,
  };

  int? sizeOf(int surahId) =>
      sizesKb.length == 114 ? sizesKb[surahId - 1] * 1024 : null;

  static Uri _fill(String template, int surahId) => Uri.parse(
    template
        .replaceAll('{surah3}', '$surahId'.padLeft(3, '0'))
        .replaceAll('{surah}', '$surahId'),
  );
}
