import 'package:hive/hive.dart';
import 'package:habbit_tracker/data/local/hive_type_ids.dart';
import 'package:habbit_tracker/domain/models/habbit_log.dart';

class HabbitLogAdapter extends TypeAdapter<HabbitLog> {
  @override
  final int typeId = HiveObjectType.habbitLog.typeId;

  @override
  HabbitLog read(BinaryReader reader) {
    return HabbitLog(
      id: reader.readString(),
      habbitId: reader.readString(),
      day: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      completed: reader.readBool(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      isManual: reader.readBool(),
    );
  }

  @override
  void write(BinaryWriter writer, HabbitLog obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.habbitId);
    writer.writeInt(obj.day.millisecondsSinceEpoch);
    writer.writeBool(obj.completed);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeBool(obj.isManual);
  }
}