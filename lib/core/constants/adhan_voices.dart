import 'package:sakina/core/constants/app_enums.dart';

/// The one list of adhan voices. To add one: add it here, add its key to
/// `AdhanVoices.kt` only if its sound is bundled, and give it either a file in
/// `res/raw/adhan_<key>.mp3` or a [downloadUrl].
///
/// A [downloadUrl] needs a licence that allows it, checked at the source and
/// written down in [licenseNote]. Leave it `null` otherwise: the user can add a
/// link or a file. Never put a guessed address here.
enum Muadhin implements StoredEnum {
  aaqib(
    'aaqib',
    'القارئ عاقب عزيز',
    'واضح ومختصر',
    isBundled: true,
    licenseNote: 'ملكية عامة (CC0)',
    source: 'commons.wikimedia.org',
  ),
  abdelbasset('abdelbasset', 'الشيخ عبد الباسط عبد الصمد', 'تلاوة مصرية خاشعة'),
  refaat('refaat', 'الشيخ محمد رفعت', 'الطابع المصري الكلاسيكي'),
  afasy('afasy', 'الشيخ مشاري راشد العفاسي', 'أذان عذب وحديث'),

  /// A WebM video of which only the sound is played.
  makkah(
    'makkah',
    'أذان الحرم المكي',
    'تسجيل من داخل الحرم، ٢٠١٣',
    downloadUrl:
        'https://upload.wikimedia.org/wikipedia/commons/a/a7/'
        'Adhan%2C_Great_Mosque_of_Mecca_-_Jan_21%2C_2013.webm',
    estimatedSizeKb: 9141,
    licenseNote: 'تصوير Seyfula Islam، رخصة CC BY 3.0',
    source: 'commons.wikimedia.org',
  ),
  casablanca(
    'casablanca',
    'مسجد الحسن الثاني، الدار البيضاء',
    'تسجيل ميداني مع صوت البحر والناس',
    downloadUrl:
        'https://upload.wikimedia.org/wikipedia/commons/transcoded/9/9c/'
        'Llamada_a_oraci%C3%B3n_Mezquita_Hassan_II.wav/'
        'Llamada_a_oraci%C3%B3n_Mezquita_Hassan_II.wav.mp3',
    estimatedSizeKb: 2885,
    licenseNote: 'تسجيل Fraguando، رخصة CC BY-SA 4.0',
    source: 'commons.wikimedia.org',
  ),

  /// A file the user picked from the phone.
  custom('custom', 'صوت من جهازك', 'أي ملف صوتي تختاره');

  const Muadhin(
    this.key,
    this.labelAr,
    this.styleAr, {
    this.isBundled = false,
    this.downloadUrl,
    this.estimatedSizeKb,
    this.licenseNote,
    this.source,
  });

  /// Also the id in `AdhanVoices.kt` and the name of the sound file.
  @override
  final String key;
  final String labelAr;
  final String styleAr;

  /// Part of the app, in `res/raw`.
  final bool isBundled;
  final String? downloadUrl;
  final int? estimatedSizeKb;
  final String? licenseNote;
  final String? source;
}
