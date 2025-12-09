import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsStreamProvider);
    return transactionsAsync.when(
      data: (transactions) {
        final totals = _calculateTotals(transactions);
        return ListView(
          padding: const EdgeInsets.only(bottom: 140),
          children: [
            _ReportCard(
              title: 'Balance overview',
              value: '₹${totals.balance.toStringAsFixed(2)}',
              trend:
                  'Income ₹${totals.income.toStringAsFixed(0)} · Expense ₹${totals.expense.toStringAsFixed(0)}',
            ),
            const SizedBox(height: AppSpacing.md),
            _TopCategorySection(transactions: transactions),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  _Totals _calculateTotals(List<Transaction> transactions) {
    double income = 0;
    double expense = 0;
    for (final tx in transactions) {
      if (tx.type == TransactionType.income) {
        income += tx.amount;
      } else {
        expense += tx.amount;
      }
    }
    return _Totals(income: income, expense: expense);
  }
}

class _Totals {
  const _Totals({required this.income, required this.expense});
  final double income;
  final double expense;
  double get balance => income - expense;
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.title,
    required this.value,
    required this.trend,
  });

  final String title;
  final String value;
  final String trend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppSpacing.cardRadius,
        border: Border.all(color: AppColors.surfaceBright),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            trend,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}

class _TopCategorySection extends StatelessWidget {
  const _TopCategorySection({required this.transactions});

  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context) {
    final spendByCategory = <String, double>{};
    for (final tx in transactions.where((t) => t.type == TransactionType.expense)) {
      spendByCategory[tx.category] = (spendByCategory[tx.category] ?? 0) + tx.amount;
    }
    if (spendByCategory.isEmpty) {
      return const _ReportCard(
        title: 'Top category',
        value: '—',
        trend: 'Add expenses to see category insights',
      );
    }
    final entries = spendByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = entries.first;
    final total = spendByCategory.values.fold<double>(0, (sum, value) => sum + value);

    return _ReportCard(
      title: 'Top category',
      value: '${top.key} · ₹${top.value.toStringAsFixed(0)}',
      trend: total > 0 ? '${(top.value / total * 100).toStringAsFixed(1)}% of expenses' : '—',
    );
  }
}
