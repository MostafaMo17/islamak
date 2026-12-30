/// Points at a passage of the Quran without containing its text. The text is
/// always read from the imported, verified Quran data.
final class QuranRef {
  const QuranRef({
    required this.surahId,
    required this.startAyah,
    required this.endAyah,
  });

  final int surahId;
  final int startAyah;
  final int endAyah;

  @override
  bool operator ==(Object other) =>
      other is QuranRef &&
      other.surahId == surahId &&
      other.startAyah == startAyah &&
      other.endAyah == endAyah;

  @override
  int get hashCode => Object.hash(surahId, startAyah, endAyah);
}
