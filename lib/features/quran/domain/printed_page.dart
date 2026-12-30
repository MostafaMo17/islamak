import 'package:sakina/features/quran/domain/quran_models.dart';

/// One of the lines of a page of the printed Madani Mushaf.
sealed class PrintedLine {
  const PrintedLine();
}

final class SurahTitleLine extends PrintedLine {
  const SurahTitleLine(this.firstAyah);

  final Ayah firstAyah;
}

final class BasmalaLine extends PrintedLine {
  const BasmalaLine();
}

final class TextLine extends PrintedLine {
  const TextLine(this.parts);

  final List<LinePart> parts;
}

/// What one ayah has on one line.
final class LinePart {
  const LinePart(this.ayah, this.text, {required this.isEnd});

  final Ayah ayah;
  final String text;

  /// Whether the ayah, and so its number, ends here.
  final bool isEnd;
}

/// The lines of a page exactly as printed: 15, or 8 on the first two pages.
/// `null` when the imported text does not say where its lines begin.
List<PrintedLine>? printedLinesOf(List<Ayah> ayahs) {
  if (ayahs.isEmpty || !ayahs.first.printedText.startsWith('\n')) return null;
  final lines = <PrintedLine>[];
  var parts = <LinePart>[];
  void endLine() {
    if (parts.isNotEmpty) lines.add(TextLine(parts));
    parts = [];
  }

  for (final ayah in ayahs) {
    if (ayah.number == 1) {
      endLine();
      lines.add(SurahTitleLine(ayah));
      // Surah 1 has it as an ayah, surah 9 not at all.
      if (ayah.surahId != 1 && ayah.surahId != 9) {
        lines.add(const BasmalaLine());
      }
    }
    final pieces = ayah.printedText.split('\n');
    for (final (index, piece) in pieces.indexed) {
      if (index > 0) endLine();
      if (piece.isEmpty) continue;
      parts.add(LinePart(ayah, piece, isEnd: index == pieces.length - 1));
    }
  }
  endLine();
  return lines;
}
