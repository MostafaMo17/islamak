import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/app_enums.dart';

final class Surah {
  const Surah({
    required this.id,
    required this.nameAr,
    required this.revelationType,
    required this.ayahCount,
    required this.startPage,
  });

  final int id;
  final String nameAr;
  final RevelationType revelationType;
  final int ayahCount;
  final int startPage;
}

final class Ayah {
  const Ayah({
    required this.id,
    required this.surahId,
    required this.number,
    required this.page,
    required this.juz,
    required this.hizb,
    required this.textUthmani,
    String? printedText,
  }) : printedText = printedText ?? textUthmani;

  /// See `ayahIdOf`.
  final int id;
  final int surahId;
  final int number;
  final int page;
  final int juz;
  final int hizb;
  final String textUthmani;

  /// The same words, with a newline before each one that begins a line in the
  /// printed Mushaf.
  final String printedText;
}

final class AyahSearchHit {
  const AyahSearchHit({required this.ayah, required this.surahNameAr});

  final Ayah ayah;
  final String surahNameAr;
}

/// At most one per ayah.
final class AyahBookmark {
  const AyahBookmark({
    required this.id,
    required this.ayahId,
    required this.surahId,
    required this.page,
    required this.createdAt,
    required this.tag,
    this.note,
  });

  final String id;
  final int ayahId;
  final int surahId;
  final int page;
  final DateTime createdAt;
  final BookmarkTag tag;
  final String? note;
}

/// Where to open the reader: a page, an ayah to highlight, or both.
final class QuranTarget {
  const QuranTarget({this.page, this.ayahId});

  /// Reads `?page=` and `?ayah=`. `null` when neither is usable.
  static QuranTarget? fromQuery(Map<String, String> query) {
    final page = int.tryParse(query['page'] ?? '');
    final ayahId = int.tryParse(query['ayah'] ?? '');
    final isPageValid =
        page != null && page >= 1 && page <= AppConstants.totalMushafPages;
    if (!isPageValid && ayahId == null) return null;
    return QuranTarget(page: isPageValid ? page : null, ayahId: ayahId);
  }

  final int? page;
  final int? ayahId;

  @override
  bool operator ==(Object other) =>
      other is QuranTarget && other.page == page && other.ayahId == ayahId;

  @override
  int get hashCode => Object.hash(page, ayahId);
}
