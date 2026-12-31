import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/app_enums.dart';

/// The optional reminders. All of them are off until the user turns them on.
enum ReminderKind implements StoredEnum {
  friday(
    'friday',
    'يوم الجمعة',
    'سورة الكهف والصلاة على النبي ﷺ',
    defaultMinutes: 10 * 60,
    weekday: DateTime.friday,
  ),
  morningAdhkar(
    'morning_adhkar',
    'أذكار الصباح',
    'كل يوم',
    defaultMinutes: 6 * 60,
  ),
  eveningAdhkar(
    'evening_adhkar',
    'أذكار المساء',
    'كل يوم',
    defaultMinutes: 17 * 60,
  ),
  khatmah(
    'khatmah',
    'ورد الختمة',
    'كل يوم، ما دامت عندك خطة ختمة',
    defaultMinutes: 20 * 60,
  ),
  sadaqah(
    'sadaqah',
    'دعاء الصدقة الجارية',
    'عصر كل جمعة، دعاء لـ ${AppConstants.dedicationName}',
    defaultMinutes: 16 * 60 + 30,
    weekday: DateTime.friday,
  );

  const ReminderKind(
    this.key,
    this.labelAr,
    this.detailAr, {
    required this.defaultMinutes,
    this.weekday,
  });

  @override
  final String key;
  final String labelAr;
  final String detailAr;

  /// Since midnight.
  final int defaultMinutes;

  /// `DateTime.friday`, or `null` for every day.
  final int? weekday;
}
