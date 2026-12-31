/// A tafsir on this phone.
final class TafsirSource {
  const TafsirSource({
    required this.id,
    required this.nameAr,
    this.storedBytes = 0,
  });

  /// Ships with the app, is chosen at first, and can never be deleted.
  static const TafsirSource muyassar = TafsirSource(
    id: 'muyassar',
    nameAr: 'التفسير الميسر',
  );

  final String id;
  final String nameAr;

  /// 0 for the bundled one.
  final int storedBytes;
}

/// What one tafsir says about an ayah. Often it explains several ayahs together.
typedef TafsirText = ({String text, int firstAyah, int lastAyah});

/// A tafsir that can be downloaded, one file for each surah.
final class TafsirOffer {
  const TafsirOffer({
    required this.id,
    required this.nameAr,
    required this.authorAr,
    required this.sourceAr,
    required this.downloadBytes,
    required this.storedBytes,
    required this.baseUrl,
  });

  /// Add one only after checking at the source that it covers every ayah and may
  /// be shared. Others were left out for a reason: the Ibn Kathir of the same
  /// source has the footnotes of a modern edition, and Al-Jalalayn could not be
  /// checked.
  static const List<TafsirOffer> all = [
    TafsirOffer(
      id: 'saadi',
      nameAr: 'تفسير السعدي',
      authorAr: 'الشيخ عبد الرحمن بن ناصر السعدي (ت ١٣٧٦ هـ)',
      sourceAr: 'من مكتبة QUL عبر مشروع tafsir_api المفتوح',
      // Compressed on the way, and passages for several ayahs are kept once.
      downloadBytes: 4500 * 1024,
      storedBytes: 5485 * 1024,
      // A fixed version, so the text that was checked is the text that arrives.
      baseUrl:
          'https://cdn.jsdelivr.net/gh/spa5k/tafsir_api'
          '@3dc9adbd08e899343a55ae1883fb32dc6fa2e480/tafsir/ar-tafsir-as-saadi',
    ),
  ];

  final String id;
  final String nameAr;
  final String authorAr;
  final String sourceAr;
  final int downloadBytes;
  final int storedBytes;
  final String baseUrl;

  Uri urlOf(int surahId) => Uri.parse('$baseUrl/$surahId.json');
}
