import 'package:drift/drift.dart';
import 'package:sakina/core/constants/app_enums.dart';

/// Stores an enum by its stable [StoredEnum.key]. Drift's own `textEnum` would
/// store the Dart name, which breaks existing rows when a value is renamed.
class StoredEnumConverter<T extends StoredEnum>
    extends TypeConverter<T, String> {
  const StoredEnumConverter(this.values);

  final List<T> values;

  @override
  T fromSql(String fromDb) => values.firstWhere((value) => value.key == fromDb);

  @override
  String toSql(T value) => value.key;
}
