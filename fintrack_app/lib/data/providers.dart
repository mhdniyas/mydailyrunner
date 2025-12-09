import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import 'db/hive_boxes.dart';
import 'models/reminder.dart';
import 'models/transaction.dart';
import 'repositories/reminder_repository.dart';
import 'repositories/transaction_repository.dart';

final transactionBoxProvider = Provider<Box<Transaction>>((ref) {
  return Hive.box<Transaction>(HiveBoxes.transactions);
});

final reminderBoxProvider = Provider<Box<Reminder>>((ref) {
  return Hive.box<Reminder>(HiveBoxes.reminders);
});

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(ref.watch(transactionBoxProvider));
});

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  return ReminderRepository(ref.watch(reminderBoxProvider));
});

final transactionsStreamProvider = StreamProvider<List<Transaction>>((ref) {
  return ref.watch(transactionRepositoryProvider).watchAll();
});

final remindersStreamProvider = StreamProvider<List<Reminder>>((ref) {
  return ref.watch(reminderRepositoryProvider).watchAll();
});
