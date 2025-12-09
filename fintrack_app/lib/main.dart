import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/theme/app_theme.dart';
import 'data/db/hive_boxes.dart';
import 'data/models/reminder.dart';
import 'data/models/transaction.dart';
import 'features/dashboard/dashboard_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TransactionAdapter());
  Hive.registerAdapter(ReminderAdapter());
  await Hive.openBox<Transaction>(HiveBoxes.transactions);
  await Hive.openBox<Reminder>(HiveBoxes.reminders);

  runApp(const ProviderScope(child: FinTrackApp()));
}

class FinTrackApp extends StatelessWidget {
  const FinTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FinTrack',
      theme: AppTheme.light,
      home: const DashboardShell(),
    );
  }
}
