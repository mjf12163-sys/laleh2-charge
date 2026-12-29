import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../providers/providers.dart';

class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Show expenses of the latest month for now
    final monthsAsync = ref.watch(monthsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('هزینه‌های مشاعات و قبوض'),
      ),
      body: monthsAsync.when(
        data: (months) {
          if (months.isEmpty) {
            return const Center(child: Text('ماهی وجود ندارد'));
          }
          final latest = months.first;
          final expensesAsync = ref.watch(expensesProvider(latest.id));

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'هزینه‌های ${latest.title}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: expensesAsync.when(
                  data: (expenses) {
                    if (expenses.isEmpty) {
                      return const Center(child: Text('هزینه‌ای ثبت نشده'));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: expenses.length,
                      itemBuilder: (context, i) {
                        final e = expenses[i];
                        return Card(
                          child: ListTile(
                            leading: Icon(
                              _iconForType(e.type.name),
                              color: AppTheme.primary,
                            ),
                            title: Text(e.title),
                            subtitle: Text(e.category ?? e.type.name),
                            trailing: Text(
                              NumberFormat('#,###').format(e.amount),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('خطا: $e')),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('خطا: $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('ثبت هزینه جدید به زودی کامل می‌شود')),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('هزینه جدید'),
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'bill':
        return Icons.water_drop_outlined;
      case 'fixed':
        return Icons.cleaning_services_outlined;
      case 'variable':
        return Icons.build_outlined;
      default:
        return Icons.receipt_outlined;
    }
  }
}
