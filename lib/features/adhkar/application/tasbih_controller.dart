import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/storage/data_revision.dart';
import 'package:sakina/core/storage/preferences_service.dart';
import 'package:sakina/core/utils/clock.dart';
import 'package:sakina/features/adhkar/data/drift_adhkar_repositories.dart';
import 'package:sakina/features/adhkar/domain/adhkar_models.dart';
import 'package:sakina/features/adhkar/domain/adhkar_repositories.dart';

final tasbihRepositoryProvider = Provider<TasbihRepository>(
  (ref) => DriftTasbihRepository(
    ref.watch(appDatabaseProvider).adhkarDao,
    ref.watch(clockProvider),
  ),
);

final tasbihHapticsProvider = NotifierProvider<TasbihHapticsController, bool>(
  TasbihHapticsController.new,
);

class TasbihHapticsController extends Notifier<bool> {
  @override
  bool build() => ref.watch(preferencesServiceProvider).tasbihHaptics;

  Future<void> toggle() {
    state = !state;
    return ref.read(preferencesServiceProvider).setTasbihHaptics(state);
  }
}

final tasbihControllerProvider =
    AsyncNotifierProvider<TasbihController, TasbihState>(TasbihController.new);

/// Counts in memory first, so a tap is felt at once, and saves every count to
/// the database right after. It is the only writer, so the two cannot drift.
class TasbihController extends AsyncNotifier<TasbihState> {
  TasbihRepository get _repository => ref.read(tasbihRepositoryProvider);

  @override
  Future<TasbihState> build() {
    ref.watch(dataRevisionProvider);
    return ref.watch(tasbihRepositoryProvider).load();
  }

  Future<void> increment() {
    final session = _updateActive(
      (s) => s.copyWith(count: s.count + 1, lifetimeCount: s.lifetimeCount + 1),
    );
    if (session == null) return Future.value();
    if (ref.read(tasbihHapticsProvider)) {
      final haptics = ref.read(hapticsServiceProvider);
      unawaited(
        session.isRoundComplete ? haptics.success() : haptics.selection(),
      );
    }
    return _save(() => _repository.increment(session.id));
  }

  Future<void> reset() {
    final session = _updateActive((s) => s.copyWith(count: 0));
    if (session == null) return Future.value();
    return _save(() => _repository.reset(session.id));
  }

  Future<void> setTarget(int target) {
    final session = _updateActive((s) => s.copyWith(target: target));
    if (session == null) return Future.value();
    return _save(() => _repository.setTarget(session.id, target));
  }

  Future<void> select(int id) {
    final current = state.value;
    if (current == null) return Future.value();
    state = AsyncData(TasbihState(sessions: current.sessions, activeId: id));
    return _save(() => _repository.activate(id));
  }

  /// Blank input is ignored; an existing phrase is selected, not duplicated.
  Future<void> addPhrase(String input) async {
    final label = input.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (label.isEmpty) return;
    final updated = await _repository.addPhrase(label);
    if (ref.mounted) state = AsyncData(updated);
  }

  Future<void> deletePhrase(int id) async {
    final updated = await _repository.deletePhrase(id);
    if (ref.mounted) state = AsyncData(updated);
  }

  TasbihSession? _updateActive(TasbihSession Function(TasbihSession) change) {
    final current = state.value;
    if (current == null) return null;
    final updated = change(current.active);
    state = AsyncData(
      TasbihState(
        activeId: current.activeId,
        sessions: [
          for (final session in current.sessions)
            session.id == updated.id ? updated : session,
        ],
      ),
    );
    return updated;
  }

  /// If a write fails, show what is really stored instead of a wrong count.
  Future<void> _save(Future<void> Function() write) async {
    try {
      await write();
    } on Object {
      if (ref.mounted) ref.invalidateSelf();
      rethrow;
    }
  }
}
