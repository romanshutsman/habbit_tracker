import 'package:hive/hive.dart';
import 'package:habbit_tracker/data/local/hive_type_ids.dart';
import 'package:habbit_tracker/domain/models/habbit.dart';

class HabbitAdapter extends TypeAdapter<Habbit> {
  @override
  final int typeId = HiveObjectType.habbit.typeId;

  @override
  Habbit read(BinaryReader reader) {
    return Habbit(
      id: reader.readString(),
      name: reader.readString(),
      description: reader.readString(),
      color: reader.readInt(),
      remindAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      isCompleted: reader.readBool(),
    );
  }

  @override
  void write(BinaryWriter writer, Habbit obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.description);
    writer.writeInt(obj.color);
    writer.writeInt(obj.remindAt.millisecondsSinceEpoch);
    writer.writeBool(obj.isCompleted);
  }
}