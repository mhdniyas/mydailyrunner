import 'package:hive/hive.dart';

enum TransactionType { income, expense }

class Transaction extends HiveObject {
  Transaction({
    required this.id,
    required this.category,
    this.subCategory,
    required this.type,
    required this.amount,
    required this.date,
    this.note,
    this.reminderId,
  });

  final String id;
  final String category;
  final String? subCategory;
  final TransactionType type;
  final double amount;
  final DateTime date;
  final String? note;
  final int? reminderId;
}

class TransactionAdapter extends TypeAdapter<Transaction> {
  @override
  final int typeId = 0;

  @override
  Transaction read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read()
    };
    return Transaction(
      id: fields[0] as String,
      category: fields[1] as String,
      subCategory: fields[2] as String?,
      type: TransactionType.values[fields[3] as int],
      amount: fields[4] as double,
      date: fields[5] as DateTime,
      note: fields[6] as String?,
      reminderId: fields[7] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, Transaction obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.category)
      ..writeByte(2)
      ..write(obj.subCategory)
      ..writeByte(3)
      ..write(obj.type.index)
      ..writeByte(4)
      ..write(obj.amount)
      ..writeByte(5)
      ..write(obj.date)
      ..writeByte(6)
      ..write(obj.note)
      ..writeByte(7)
      ..write(obj.reminderId);
  }
}
