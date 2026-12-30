import 'dart:math';

import 'package:sakina/features/khatmah/domain/khatmah_plan.dart';

enum KhatmahStatus { behind, onTrack, ahead }

/// Where a plan stands on one day. Pages are spread evenly over the days, so
/// 604 pages in 30 days are 20 or 21 pages a day.
final class KhatmahProgress {
  KhatmahProgress(this.plan, DateTime today)
    : dayNumber = max(1, _daysBetween(plan.startDate, today) + 1);

  final KhatmahPlan plan;

  /// 1 on the first day. Exceeds the target when the plan runs over.
  final int dayNumber;

  int get _day => min(dayNumber, plan.targetDays);
  int get _lastRead => plan.currentPage - 1;

  /// Last page due by the end of day [day].
  int _dueBy(int day) =>
      plan.startPage + plan.totalPages * day ~/ plan.targetDays - 1;

  double get fraction =>
      ((plan.currentPage - plan.startPage) / plan.totalPages).clamp(0, 1);

  KhatmahStatus get status {
    final isOverdue = dayNumber > plan.targetDays;
    final dueBeforeToday = _dueBy(isOverdue ? _day : _day - 1);
    if (_lastRead < dueBeforeToday) return KhatmahStatus.behind;
    return _lastRead > _dueBy(_day)
        ? KhatmahStatus.ahead
        : KhatmahStatus.onTrack;
  }

  /// Pages left for today, including any that were missed. `null` when
  /// today's part is done.
  ({int first, int last})? get todayPages {
    final last = _dueBy(_day);
    return _lastRead >= last ? null : (first: plan.currentPage, last: last);
  }

  /// Calendar days, so daylight saving changes do not matter.
  static int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
}
