import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/utils/clock.dart';

/// Rebuilds on every full [every] of the clock: each second for a countdown,
/// each minute for anything that depends on the time of day.
///
/// Sleeps while its tab is hidden, another screen covers it, or the app is in
/// the background, and shows the right time as soon as it is visible again.
class TickingBuilder extends ConsumerStatefulWidget {
  const TickingBuilder({required this.every, required this.builder, super.key});

  final Duration every;

  /// `now` is rounded down to [every], so countdowns never skip a step.
  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  ConsumerState<TickingBuilder> createState() => _TickingBuilderState();
}

class _TickingBuilderState extends ConsumerState<TickingBuilder> {
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  bool _isAppVisible = true;
  bool _isWidgetVisible = true;

  DateTime _now() => ref.read(clockProvider)();

  Duration _sinceLastStep(DateTime now) => Duration(
    microseconds: now.microsecondsSinceEpoch % widget.every.inMicroseconds,
  );

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _isAppVisible = false;
        _scheduleNext();
      },
      onShow: () {
        _isAppVisible = true;
        _tick();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isWidgetVisible = TickerMode.valuesOf(context).enabled;
    _scheduleNext();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _tick() {
    setState(() {});
    _scheduleNext();
  }

  void _scheduleNext() {
    _timer?.cancel();
    _timer = _isAppVisible && _isWidgetVisible
        ? Timer(widget.every - _sinceLastStep(_now()), _tick)
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final now = _now();
    return widget.builder(context, now.subtract(_sinceLastStep(now)));
  }
}
