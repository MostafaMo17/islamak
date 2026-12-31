/// What can be ticked off for a day.
enum WorshipMark {
  fajr('الفجر'),
  dhuhr('الظهر'),
  asr('العصر'),
  maghrib('المغرب'),
  isha('العشاء'),
  adhkarMorning('أذكار الصباح'),
  adhkarEvening('أذكار المساء'),
  wird('ورد القرآن');

  const WorshipMark(this.labelAr);

  final String labelAr;

  static const List<WorshipMark> prayers = [fajr, dhuhr, asr, maghrib, isha];
  static const List<WorshipMark> others = [adhkarMorning, adhkarEvening, wird];
}

/// One day. A day without a log is a day without marks.
final class WorshipLog {
  const WorshipLog([this.marks = const {}]);

  final Set<WorshipMark> marks;

  int get prayerCount => WorshipMark.prayers.where(marks.contains).length;
  bool get hasAllPrayers => prayerCount == WorshipMark.prayers.length;
}

/// Consecutive days with all five prayers, up to [today]. A day that is not over
/// yet never breaks the row, it only does not count until it is complete.
int streakOf(Map<DateTime, WorshipLog> logs, DateTime today) {
  DateTime before(DateTime day) => DateTime(day.year, day.month, day.day - 1);
  bool isComplete(DateTime day) => logs[day]?.hasAllPrayers ?? false;
  var day = isComplete(today) ? today : before(today);
  var streak = 0;
  while (isComplete(day)) {
    streak++;
    day = before(day);
  }
  return streak;
}

abstract interface class TrackerRepository {
  /// By day, at midnight. Emits again after every change.
  Stream<Map<DateTime, WorshipLog>> watchLogs();

  Future<void> setMark(DateTime day, WorshipMark mark, {required bool isDone});
}
