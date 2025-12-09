import 'package:hive/hive.dart';

class Reminder extends HiveObject {
  Reminder({
    required this.id,
    required this.title,
    required this.dateTime,
    this.isDone = false,
    required this.notificationId,
    this.notes,
  });

  final int id;
  final String title;
  final DateTime dateTime;
  final bool isDone;
  final int notificationId;
  final String? notes;

  Reminder copyWith({
    bool? isDone,
  }) {
    return Reminder(
      id: id,
      title: title,
      dateTime: dateTime,
      notificationId: notificationId,
      notes: notes,
      isDone: isDone ?? this.isDone,
    );
  }
}

class ReminderAdapter extends TypeAdapter<Reminder> {
  @override
  final int typeId = 1;

  @override
  Reminder read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read()
    };

    return Reminder(
      id: fields[0] as int,
      title: fields[1] as String,
      dateTime: fields[2] as DateTime,
      isDone: fields[3] as bool,
      notificationId: fields[4] as int,
      notes: fields[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Reminder obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.dateTime)
      ..writeByte(3)
      ..write(obj.isDone)
      ..writeByte(4)
      ..write(obj.notificationId)
      ..writeByte(5)
      ..write(obj.notes);
  }
}
