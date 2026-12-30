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
  Stream<List<TasbihSession>> watchSessions();
  Future<int> create({required String label, required int target});
  Future<void> increment(int id);

  /// Clears the current round and keeps the lifetime total.
  Future<void> reset(int id);
}

abstract interface class DuasRepository {
  Stream<List<Dua>> watchDuas();
  Future<void> setFavorite(int id, {required bool isFavorite});
}
