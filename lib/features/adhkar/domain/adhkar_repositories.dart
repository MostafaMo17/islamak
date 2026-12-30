import 'package:sakina/features/adhkar/domain/adhkar_models.dart';

abstract interface class AdhkarRepository {
  Future<List<AdhkarCategory>> categories();
  Future<List<Dhikr>> itemsOf(int categoryId);

  /// Progress of [day] by dhikr id. A new day starts empty.
  Stream<Map<int, DhikrProgress>> watchProgress(DateTime day);

  /// Counts one repetition today, stopping at the target.
  Future<DhikrProgress> countOnce(int dhikrId);
}

abstract interface class TasbihRepository {
  /// All phrases. Creates the default ones the first time.
  Future<TasbihState> load();

  /// Adds [label], or finds the phrase that already has it, and activates it.
  Future<TasbihState> addPhrase(String label);

  /// Deletes a custom phrase with its counts. If it was active, the first
  /// phrase takes over.
  Future<TasbihState> deletePhrase(int id);

  Future<void> activate(int id);
  Future<void> setTarget(int id, int target);
  Future<void> increment(int id);

  /// Clears the current count and keeps the lifetime total.
  Future<void> reset(int id);
}

abstract interface class DuasRepository {
  Stream<List<Dua>> watchDuas();
  Future<void> setFavorite(int id, {required bool isFavorite});
}
