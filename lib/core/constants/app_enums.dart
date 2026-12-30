/// Enums shared by storage, database and more than one feature.
///
/// Persist [StoredEnum.key], never `name` or `index`: keys stay stable when a
/// value is renamed or reordered.
library;

abstract interface class StoredEnum {
  String get key;
}

T enumFromKey<T extends StoredEnum>(List<T> values, String? key, T fallback) {
  for (final value in values) {
    if (value.key == key) return value;
  }
  return fallback;
}

enum PrayerSlot implements StoredEnum {
  fajr('fajr', 'الفجر'),
  sunrise('sunrise', 'الشروق'),
  dhuhr('dhuhr', 'الظهر'),
  asr('asr', 'العصر'),
  maghrib('maghrib', 'المغرب'),
  isha('isha', 'العشاء');

  const PrayerSlot(this.key, this.labelAr);

  @override
  final String key;
  final String labelAr;

  /// Sunrise ends the Fajr window; it has no adhan of its own.
  bool get isPrayer => this != PrayerSlot.sunrise;
}

enum CalcMethod implements StoredEnum {
  egyptian('egyptian', 'الهيئة المصرية العامة للمساحة'),
  ummAlQura('umm_al_qura', 'أم القرى'),
  muslimWorldLeague('muslim_world_league', 'رابطة العالم الإسلامي'),
  karachi('karachi', 'جامعة العلوم الإسلامية بكراتشي'),
  dubai('dubai', 'دبي'),
  kuwait('kuwait', 'الكويت'),
  qatar('qatar', 'قطر'),
  singapore('singapore', 'سنغافورة'),
  turkey('turkey', 'رئاسة الشؤون الدينية التركية'),
  northAmerica('north_america', 'أمريكا الشمالية (ISNA)'),
  moonsightingCommittee('moonsighting_committee', 'لجنة رؤية الهلال');

  const CalcMethod(this.key, this.labelAr);

  @override
  final String key;
  final String labelAr;
}

/// Decides the Asr shadow length. [standard] covers Shafi, Maliki and Hanbali.
enum AsrMadhab implements StoredEnum {
  standard('standard', 'الشافعي والجمهور'),
  hanafi('hanafi', 'الحنفي');

  const AsrMadhab(this.key, this.labelAr);

  @override
  final String key;
  final String labelAr;
}

/// The keys are also the names of the sound files, `res/raw/adhan_<key>.mp3`, and
/// the ids in `AdhanVoices.kt`.
enum Muadhin implements StoredEnum {
  /// The recording that ships with the app, and so the default. CC0, see
  /// `assets/ASSETS_README.md`.
  aaqib('aaqib', 'القارئ عاقب عزيز', 'تسجيل حر مرفق مع التطبيق'),
  abdelbasset('abdelbasset', 'الشيخ عبد الباسط عبد الصمد', 'تلاوة مصرية خاشعة'),
  refaat('refaat', 'الشيخ محمد رفعت', 'الطابع المصري الكلاسيكي'),
  afasy('afasy', 'الشيخ مشاري راشد العفاسي', 'أذان عذب وحديث'),
  makkah('makkah', 'أذان الحرم المكي', 'روحانية الحرم'),

  /// A file the user picked from the phone.
  custom('custom', 'صوت من جهازك', 'أي ملف صوتي تختاره');

  const Muadhin(this.key, this.labelAr, this.descriptionAr);

  @override
  final String key;
  final String labelAr;
  final String descriptionAr;
}

enum MushafReadingTheme implements StoredEnum {
  paper('paper', 'ورقي'),
  sepia('sepia', 'سيبيا'),
  night('night', 'ليلي');

  const MushafReadingTheme(this.key, this.labelAr);

  @override
  final String key;
  final String labelAr;
}

enum RevelationType implements StoredEnum {
  meccan('meccan', 'مكية'),
  medinan('medinan', 'مدنية');

  const RevelationType(this.key, this.labelAr);

  @override
  final String key;
  final String labelAr;
}

enum MushafReadingMode implements StoredEnum {
  page('page', 'صفحات'),
  surah('surah', 'سورة');

  const MushafReadingMode(this.key, this.labelAr);

  @override
  final String key;
  final String labelAr;
}

enum BookmarkTag implements StoredEnum {
  gold('gold', 'ذهبي'),
  lapis('lapis', 'أزرق'),
  green('green', 'أخضر'),
  rose('rose', 'وردي');

  const BookmarkTag(this.key, this.labelAr);

  @override
  final String key;
  final String labelAr;
}
