/// Every location in the app. Navigate with these, never with literals.
abstract final class AppRoutes {
  static const String dedication = '/dedication';
  static const String onboarding = '/onboarding';

  static const String home = '/home';
  static const String quran = '/quran';
  static const String prayerTimes = '/prayer-times';
  static const String zad = '/zad';

  static const String qibla = '$prayerTimes/qibla';
  static const String adhan = '$prayerTimes/adhan';

  static const String adhkar = '$zad/adhkar';
  static const String tasbih = '$zad/tasbih';
  static const String recitation = '$zad/recitation';
  static const String tracker = '$zad/tracker';
  static const String duas = '$zad/duas';
  static const String khatmah = '$zad/khatmah';
  static const String fiqh = '$zad/fiqh';
  static const String sadaqah = '$zad/sadaqah';
  static const String settings = '$zad/settings';
  static const String batteryGuide = '$settings/battery-guide';
  static const String backup = '$settings/backup';
  static const String privacy = '$settings/privacy';
  static const String reminders = '$settings/reminders';
  static const String tafsirPacks = '$settings/tafsir';

  static String adhkarCategory(String slug) => '$adhkar/$slug';
  static String quranPage(int page) => '$quran?page=$page';

  /// [ayahId] as made by `ayahIdOf`. Opens its page and highlights it.
  static String quranAyah(int ayahId) => '$quran?ayah=$ayahId';
}
