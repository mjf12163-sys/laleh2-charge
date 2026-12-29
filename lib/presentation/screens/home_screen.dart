import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/providers.dart';
import '../widgets/create_month_dialog.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _createNewMonth(BuildContext context, WidgetRef ref) async {
    final months = await ref.read(monthsProvider.future);
    final units = await ref.read(unitsProvider.future);

    if (months.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('هیچ ماهی برای مبنا وجود ندارد')),
      );
      return;
    }

    final previous = months.first; // newest
    final previousCharges =
        await ref.read(unitChargesProvider(previous.id).future);

    final newMonthId = await showDialog<String>(
      context: context,
      builder: (_) => CreateMonthDialog(
        previousMonth: previous,
        previousCharges: previousCharges,
        units: units,
      ),
    );

    if (newMonthId != null && context.mounted) {
      ref.invalidate(monthsProvider);
      Navigator.pushNamed(
        context,
        AppRouter.monthDetail,
        arguments: {'monthId': newMonthId},
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monthsAsync = ref.watch(monthsProvider);
    final complexAsync = ref.watch(currentComplexProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, AppRouter.settings),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(monthsProvider);
          ref.invalidate(currentComplexProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            complexAsync.when(
              data: (complex) => Card(
                color: AppTheme.primary,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.apartment, color: Colors.white, size: 32),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              complex.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'تعداد واحدها: ${complex.unitCount}',
                        style: TextStyle(color: Colors.white.withOpacity(0.9)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'کارت: ${complex.bankCardNumber ?? AppConstants.bankCardNumber}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              loading: () => const Card(
                child: SizedBox(
                  height: 100,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
              error: (e, _) => Card(child: Text('خطا: $e')),
            ),

            const SizedBox(height: 20),

            const Text(
              'عملیات سریع',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                _ActionCard(
                  icon: Icons.people_outline_rounded,
                  title: 'واحدها و ساکنین',
                  color: AppTheme.info,
                  onTap: () => Navigator.pushNamed(context, AppRouter.units),
                ),
                _ActionCard(
                  icon: Icons.receipt_long_rounded,
                  title: 'هزینه‌ها',
                  color: AppTheme.warning,
                  onTap: () => Navigator.pushNamed(context, AppRouter.expenses),
                ),
                _ActionCard(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'صندوق',
                  color: AppTheme.success,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('جزئیات صندوق در صفحه هر ماه قابل مشاهده است'),
                      ),
                    );
                  },
                ),
                _ActionCard(
                  icon: Icons.add_circle_outline,
                  title: 'ماه جدید',
                  color: Colors.deepPurple,
                  onTap: () => _createNewMonth(context, ref),
                ),
              ],
            ),

            const SizedBox(height: 28),

            const Text(
              'صورت‌حساب ماه‌ها',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            monthsAsync.when(
              data: (months) {
                if (months.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('هنوز ماهی ثبت نشده است'),
                    ),
                  );
                }
                return Column(
                  children: months.map((m) {
                    final isLatest = months.first.id == m.id;
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              isLatest ? AppTheme.primary : Colors.grey,
                          child: const Icon(
                            Icons.calendar_today,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          m.title,
                          style: TextStyle(
                            fontWeight:
                                isLatest ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        subtitle: Text(
                          'صندوق: ${_formatAmount(m.currentFundBalance)} هزار تومان'
                          '${m.isClosed ? ' • بسته شده' : ' • باز'}',
                        ),
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRouter.monthDetail,
                            arguments: {'monthId': m.id},
                          );
                        },
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => Text('خطا در بارگذاری ماه‌ها: $e'),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createNewMonth(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('ماه جدید'),
      ),
    );
  }

  String _formatAmount(double value) {
    final formatter = NumberFormat('#,###.##', 'en');
    return formatter.format(value);
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: color),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
