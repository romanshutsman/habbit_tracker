import 'package:hive/hive.dart';
import 'package:habbit_tracker/data/local/habbit_adapter.dart';
import 'package:habbit_tracker/data/local/habbit_log_adapter.dart';
import 'package:habbit_tracker/data/local/hive_type_ids.dart';

/// Registers every Hive [TypeAdapter] used by the app. Call once before [Hive.openBox].
void registerHiveAdapters() {
  _register(HiveObjectType.habbit, HabbitAdapter());
  _register(HiveObjectType.habbitLog, HabbitLogAdapter());
  // _register(HiveObjectType.settings, SettingsAdapter());
}

void _register<T>(HiveObjectType type, TypeAdapter<T> adapter) {
  assert(
    adapter.typeId == type.typeId,
    'Adapter typeId ${adapter.typeId} must match ${type.name} (${type.typeId})',
  );
  if (!Hive.isAdapterRegistered(type.typeId)) {
    Hive.registerAdapter(adapter);
  }
}
