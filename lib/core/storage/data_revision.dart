import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Changes when stored data was replaced from outside, by restoring a backup.
/// Anything that keeps a copy of stored data in memory watches it.
final dataRevisionProvider = NotifierProvider<DataRevision, int>(
  DataRevision.new,
);

class DataRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}
