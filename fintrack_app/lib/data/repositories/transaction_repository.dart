import 'package:hive/hive.dart';

import '../db/hive_boxes.dart';
import '../models/transaction.dart';

class TransactionRepository {
  TransactionRepository(this._box);

  final Box<Transaction> _box;

  static TransactionRepository create() {
    return TransactionRepository(Hive.box<Transaction>(HiveBoxes.transactions));
  }

  List<Transaction> getAll() {
    final data = _box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return data;
  }

  Stream<List<Transaction>> watchAll() async* {
    yield getAll();
    await for (final _ in _box.watch()) {
      yield getAll();
    }
  }

  Future<void> add(Transaction transaction) async {
    await _box.put(transaction.id, transaction);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> clear() async {
    await _box.clear();
  }

  double getTotalIncome() {
    return _box.values
        .where((tx) => tx.type == TransactionType.income)
        .fold<double>(0, (sum, tx) => sum + tx.amount);
  }

  double getTotalExpense() {
    return _box.values
        .where((tx) => tx.type == TransactionType.expense)
        .fold<double>(0, (sum, tx) => sum + tx.amount);
  }
}
