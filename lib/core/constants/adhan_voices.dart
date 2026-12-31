import 'package:sakina/core/constants/app_enums.dart';

/// The one list of adhan voices, the preferred ones first. To add one: add it here
/// and add its key to `AdhanVoices.kt`.
///
/// Whether a voice is part of the app is not written here, because it depends only
/// on the file `res/raw/adhan_<key>.mp3`: Android reports it, see `AdhanVoices`. Put
/// a file there with `scripts/fetch_adhan_voices.ps1`.
///
/// The app offers no downloads of its own: no complete recording was found whose
/// licence could be checked, see `assets/AUDIO_SOURCES.md`. Users can add a link or
/// a file.
enum Muadhin implements StoredEnum {
  abdelbasset('abdelbasset', 'الشيخ عبد الباسط عبد الصمد', 'تلاوة مصرية خاشعة'),
  afasy('afasy', 'الشيخ مشاري راشد العفاسي', 'صوت عذب وهادئ'),
  nakshabandi('nakshabandi', 'الشيخ سيد النقشبندي', 'أذان وروحانية خالصة'),
  refaat('refaat', 'الشيخ محمد رفعت', 'الطابع المصري الكلاسيكي'),
  makkah('makkah', 'أذان الحرم المكي', 'روحانية الحرم'),
  aaqib('aaqib', 'القارئ عاقب عزيز', 'واضح ومختصر'),

  /// A file the user picked from the phone.
  custom('custom', 'صوت من جهازك', 'أي ملف صوتي تختاره');

  const Muadhin(this.key, this.labelAr, this.styleAr);

  /// Also the id in `AdhanVoices.kt` and the name of the sound file.
  @override
  final String key;
  final String labelAr;
  final String styleAr;
}
