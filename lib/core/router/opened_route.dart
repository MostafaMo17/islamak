import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';

/// A tap on a notification. Every tap is a new object, so the same route can be
/// opened twice in a row.
final class OpenedRoute {
  OpenedRoute(this.location);

  final String location;
}

/// The screen that a reminder asks for: the one that started the app, and every
/// one after that.
final openedRouteProvider = StreamProvider<OpenedRoute>((ref) {
  final service = ref.watch(adhanSchedulerServiceProvider);
  final routes = StreamController<OpenedRoute>();
  void add(String location) {
    if (!routes.isClosed) routes.add(OpenedRoute(location));
  }

  final subscription = service.openedRoutes.listen(add);
  unawaited(
    service.takeLaunchRoute().then((result) {
      if (result.valueOrNull case final location?) add(location);
    }),
  );
  ref.onDispose(() {
    subscription.cancel();
    routes.close();
  });
  return routes.stream;
});
