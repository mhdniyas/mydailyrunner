import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../data/models/reminder.dart';
import '../../data/providers.dart';

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remindersAsync = ref.watch(remindersStreamProvider);
    return remindersAsync.when(
      data: (reminders) {
        if (reminders.isEmpty) {
          return const _EmptyReminders();
        }
        final isWide = MediaQuery.of(context).size.width > 900;
        return GridView.builder(
          padding: const EdgeInsets.only(bottom: 140),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isWide ? 3 : 2,
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            childAspectRatio: 1.4,
          ),
          itemCount: reminders.length,
          itemBuilder: (context, index) {
            final reminder = reminders[index];
            return _ReminderCard(reminder: reminder);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}

class _ReminderCard extends ConsumerWidget {
  const _ReminderCard({required this.reminder});

  final Reminder reminder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formatter = DateFormat('EEE · MMM d · h:mm a');
    final subtitle = formatter.format(reminder.dateTime);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: AppSpacing.cardRadius,
        border: Border.all(color: AppColors.surface),
        gradient: LinearGradient(
          colors: reminder.isDone
              ? const [Color(0xFFE2E8F0), Color(0xFFD9E2EC)]
              : const [Color(0xFFFFFFFF), Color(0xFFE2E8F0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                reminder.isDone ? 'Completed' : 'Upcoming',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              Checkbox(
                value: reminder.isDone,
                onChanged: (value) {
                  ref.read(reminderRepositoryProvider).toggleDone(
                        reminder.id,
                        value ?? false,
                      );
                },
              ),
            ],
          ),
          const Spacer(),
          Text(
            reminder.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          if (reminder.notes?.isNotEmpty == true) ...[
            const SizedBox(height: 6),
            Text(
              reminder.notes!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          Align(
            alignment: Alignment.bottomRight,
            child: IconButton(
              tooltip: 'Delete reminder',
              onPressed: () => ref.read(reminderRepositoryProvider).delete(reminder.id),
              icon: const Icon(Icons.delete_outline),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyReminders extends StatelessWidget {
  const _EmptyReminders();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.alarm_off, size: 48, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text(
            'No reminders scheduled',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + while on the Reminders tab to create one.',
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}
