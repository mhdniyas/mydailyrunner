import 'package:hive/hive.dart';

import '../db/hive_boxes.dart';
import '../models/reminder.dart';

class ReminderRepository {
  ReminderRepository(this._box);

  final Box<Reminder> _box;

  static ReminderRepository create() {
    return ReminderRepository(Hive.box<Reminder>(HiveBoxes.reminders));
  }

  List<Reminder> getAll() {
    final data = _box.values.toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return data;
  }

  Stream<List<Reminder>> watchAll() async* {
    yield getAll();
    await for (final _ in _box.watch()) {
      yield getAll();
    }
  }

  Future<void> add(Reminder reminder) async {
    await _box.put(reminder.id, reminder);
  }

  Future<void> delete(int id) async {
    await _box.delete(id);
  }

  Future<void> toggleDone(int id, bool isDone) async {
    final reminder = _box.get(id);
    if (reminder == null) return;
    await _box.put(id, reminder.copyWith(isDone: isDone));
  }

  Future<void> clear() async {
    await _box.clear();
  }
}
