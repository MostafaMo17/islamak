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
    required this.textUthmani,
  });

  final int id;
  final int surahId;
  final int number;
  final int page;
  final int juz;
  final String textUthmani;
}

final class AyahSearchHit {
  const AyahSearchHit({required this.ayah, required this.surahNameAr});

  final Ayah ayah;
  final String surahNameAr;
}

final class AyahBookmark {
  const AyahBookmark({
    required this.id,
    required this.ayahId,
    required this.surahId,
    required this.page,
    required this.createdAt,
    this.colorTag,
    this.note,
  });

  final String id;
  final int ayahId;
  final int surahId;
  final int page;
  final DateTime createdAt;
  final String? colorTag;
  final String? note;
}
