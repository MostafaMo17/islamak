import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Moves a scroll view slowly upwards. At the end it waits as long as reading
/// the last screen takes, then calls [onEnd]. A page that fits the screen has
/// nothing to scroll, so it only waits, as long as reading a whole page takes.
class AutoScroller {
  AutoScroller({
    required TickerProvider vsync,
    required this.controller,
    required this.onEnd,
  }) {
    _ticker = vsync.createTicker(_onTick);
  }

  /// Slow, medium and fast, in logical pixels per second.
  static const List<double> speeds = [12, 24, 42];

  /// Asked on every frame, because each page has its own.
  final ScrollController? Function() controller;
  final VoidCallback onEnd;

  late final Ticker _ticker;
  double _speed = speeds[1];
  Duration _last = Duration.zero;
  double _waited = 0;

  bool get isRunning => _ticker.isActive;

  void start(int speedIndex) {
    _speed = speeds[speedIndex.clamp(0, speeds.length - 1)];
    if (isRunning) return;
    _last = Duration.zero;
    _waited = 0;
    _ticker.start();
  }

  void stop() => _ticker.stop();

  void dispose() => _ticker.dispose();

  void _onTick(Duration elapsed) {
    final seconds = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    final controller = this.controller();
    if (controller == null || !controller.hasClients) return;

    final position = controller.position;
    final step = _speed * seconds;
    if (position.pixels < position.maxScrollExtent) {
      _waited = 0;
      controller.jumpTo(min(position.pixels + step, position.maxScrollExtent));
      return;
    }
    _waited += step;
    final screens = position.maxScrollExtent > 0 ? 0.8 : 2.5;
    if (_waited >= position.viewportDimension * screens) {
      _waited = 0;
      onEnd();
    }
  }
}
