import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Read the current time through this so tests can fix it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Midnight at the start of today. Changes at the next midnight, or when the
/// app comes back to the foreground on another day.
final todayProvider = Provider.autoDispose<DateTime>((ref) {
  final now = ref.watch(clockProvider)();
  final midnight = DateTime(now.year, now.month, now.day + 1);
  final untilMidnight = midnight.difference(
    DateTime(now.year, now.month, now.day, now.hour, now.minute, now.second),
  );
  final timer = Timer(untilMidnight, ref.invalidateSelf);
  final lifecycle = AppLifecycleListener(onShow: ref.invalidateSelf);
  ref.onDispose(() {
    timer.cancel();
    lifecycle.dispose();
  });
  return DateTime(now.year, now.month, now.day);
});
