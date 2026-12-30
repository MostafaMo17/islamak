import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/error/result.dart';

/// Pushes the next prayers to the Android home screen widget, which renders
/// them natively without starting Flutter.
abstract interface class HomeWidgetContract {
  Future<Result<void>> updatePrayerTimes({
    required Map<PrayerSlot, DateTime> times,
    required String locationLabel,
    required String hijriDate,
  });
}
