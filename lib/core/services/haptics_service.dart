import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final hapticsServiceProvider = Provider<HapticsService>(
  (ref) => const SystemHapticsService(),
);

abstract interface class HapticsService {
  /// Tab changes and selections.
  Future<void> selection();

  /// A single tasbih or dhikr count.
  Future<void> light();

  /// A completed target.
  Future<void> success();
}

class SystemHapticsService implements HapticsService {
  const SystemHapticsService();

  @override
  Future<void> selection() => HapticFeedback.selectionClick();

  @override
  Future<void> light() => HapticFeedback.lightImpact();

  @override
  Future<void> success() => HapticFeedback.mediumImpact();
}
