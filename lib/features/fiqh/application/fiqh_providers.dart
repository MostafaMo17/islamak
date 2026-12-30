import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sakina/core/database/app_database.dart';
import 'package:sakina/features/fiqh/data/drift_fiqh_repository.dart';
import 'package:sakina/features/fiqh/domain/fiqh_entry.dart';

final fiqhRepositoryProvider = Provider<FiqhRepository>(
  (ref) => DriftFiqhRepository(ref.watch(appDatabaseProvider).fiqhDao),
);

final fiqhEntriesProvider = StreamProvider.autoDispose<List<FiqhEntry>>(
  (ref) => ref.watch(fiqhRepositoryProvider).watchEntries(),
);
