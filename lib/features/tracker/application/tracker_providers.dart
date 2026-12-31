import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/features/tracker/data/drift_tracker_repository.dart';
import 'package:sakina/features/tracker/domain/worship_log.dart';

final trackerRepositoryProvider = Provider<TrackerRepository>(
  (ref) => DriftTrackerRepository(
    ref.watch(appDatabaseProvider).trackerDao,
    ref.watch(clockProvider),
  ),
);

final worshipLogsProvider = StreamProvider<Map<DateTime, WorshipLog>>(
  (ref) => ref.watch(trackerRepositoryProvider).watchLogs(),
);

/// Prayers ticked off today, or `null` for someone who does not use the tracker.
final trackedPrayersTodayProvider = Provider<int?>((ref) {
  final logs = ref.watch(worshipLogsProvider).value;
  if (logs == null || logs.isEmpty) return null;
  return logs[ref.watch(todayProvider)]?.prayerCount ?? 0;
});
