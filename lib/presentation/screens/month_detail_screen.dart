import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/models.dart';
import '../../services/export_service.dart';
import '../providers/providers.dart';
import '../widgets/edit_payment_dialog.dart';
import '../widgets/add_expense_dialog.dart';

class MonthDetailScreen extends ConsumerStatefulWidget {
  final String monthId;

  const MonthDetailScreen({super.key, required this.monthId});

  @override
  ConsumerState<MonthDetailScreen> createState() => _MonthDetailScreenState();
}

class _MonthDetailScreenState extends ConsumerState<MonthDetailScreen> {
  final _exportKey = GlobalKey();
  final _exportService = ExportService();
  bool _busy = false;

  Future<void> _recalculate() async {
    setState(() => _busy = true);
    try {
      final month = await ref.read(monthDetailProvider(widget.monthId).future);
      final charges = await ref.read(unitChargesProvider(widget.monthId).future);
      final expenses = await ref.read(expensesProvider(widget.monthId).future);
      final units = await ref.read(unitsProvider.future);

      if (month == null) return;
      if (month.isClosed) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('این ماه بسته شده و قابل تغییر نیست')),
          );
        }
        return;
      }

      final engine = ref.read(calculationEngineProvider);
      final result = engine.recalculateFullMonth(
        month: month,
        charges: charges,
        expenses: expenses,
        units: units,
      );

      final monthRepo = ref.read(monthRepositoryProvider);
      final chargeRepo = ref.read(unitChargeRepositoryProvider);

      await monthRepo.update(result.month);
      for (final c in result.charges) {
        await chargeRepo.update(c);
      }

      ref.invalidate(monthDetailProvider(widget.monthId));
      ref.invalidate(unitChargesProvider(widget.monthId));
      ref.invalidate(monthsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('محاسبه مجدد با موفقیت انجام شد')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا در محاسبه: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleCloseMonth(MonthModel month) async {
    final newClosed = !month.isClosed;
    final msg = newClosed
        ? 'ماه بسته شود؟ بعد از بستن، ویرایش محدود می‌شود.'
        : 'ماه دوباره باز شود؟';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(newClosed ? 'بستن ماه' : 'باز کردن ماه'),
        content: Text(msg),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('انصراف')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('تأیید')),
        ],
      ),
    );
    if (ok != true) return;

    final repo = ref.read(monthRepositoryProvider);
    await repo.update(month.copyWith(isClosed: newClosed, updatedAt: DateTime.now()));
    ref.invalidate(monthDetailProvider(widget.monthId));
    ref.invalidate(monthsProvider);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(newClosed ? 'ماه بسته شد' : 'ماه باز شد')),
      );
    }
  }

  Future<void> _exportPdf() async {
    final month = await ref.read(monthDetailProvider(widget.monthId).future);
    final charges = await ref.read(unitChargesProvider(widget.monthId).future);
    final expenses = await ref.read(expensesProvider(widget.monthId).future);
    final complex = await ref.read(currentComplexProvider.future);
    if (month == null) return;

    setState(() => _busy = true);
    try {
      await _exportService.sharePdf(
        month: month,
        charges: charges,
        expenses: expenses,
        complex: complex,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا در ساخت PDF: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportJpg() async {
    setState(() => _busy = true);
    try {
      await _exportService.shareAsImage(
        _exportKey,
        fileName: 'charge_${widget.monthId}',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا در ساخت تصویر: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showExportOptions() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
              title: const Text('خروجی PDF'),
              onTap: () {
                Navigator.pop(ctx);
                _exportPdf();
              },
            ),
            ListTile(
              leading: const Icon(Icons.image, color: Colors.blue),
              title: const Text('خروجی تصویر (PNG)'),
              onTap: () {
                Navigator.pop(ctx);
                _exportJpg();
              },
            ),
            ListTile(
              leading: const Icon(Icons.print),
              title: const Text('چاپ مستقیم'),
              onTap: () async {
                Navigator.pop(ctx);
                final month = await ref.read(monthDetailProvider(widget.monthId).future);
                final charges = await ref.read(unitChargesProvider(widget.monthId).future);
                final expenses = await ref.read(expensesProvider(widget.monthId).future);
                final complex = await ref.read(currentComplexProvider.future);
                if (month == null) return;
                await _exportService.printPdf(
                  month: month,
                  charges: charges,
                  expenses: expenses,
                  complex: complex,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final monthAsync = ref.watch(monthDetailProvider(widget.monthId));
    final chargesAsync = ref.watch(unitChargesProvider(widget.monthId));
    final expensesAsync = ref.watch(expensesProvider(widget.monthId));

    return Scaffold(
      appBar: AppBar(
        title: monthAsync.when(
          data: (m) => Text(m?.title ?? 'جزئیات ماه'),
          loading: () => const Text('...'),
          error: (_, __) => const Text('خطا'),
        ),
        actions: [
          if (_busy)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              ),
            )
          else ...[
            IconButton(
              icon: const Icon(Icons.calculate_outlined),
              tooltip: 'محاسبه مجدد',
              onPressed: _recalculate,
            ),
            IconButton(
              icon: const Icon(Icons.share_outlined),
              tooltip: 'خروجی PDF / تصویر',
              onPressed: _showExportOptions,
            ),
            monthAsync.maybeWhen(
              data: (m) => m == null
                  ? const SizedBox.shrink()
                  : IconButton(
                      icon: Icon(m.isClosed ? Icons.lock_open : Icons.lock_outline),
                      tooltip: m.isClosed ? 'باز کردن ماه' : 'بستن ماه',
                      onPressed: () => _toggleCloseMonth(m),
                    ),
              orElse: () => const SizedBox.shrink(),
            ),
          ],
        ],
      ),
      body: monthAsync.when(
        data: (month) {
          if (month == null) {
            return const Center(child: Text('ماه یافت نشد'));
          }
          final isClosed = month.isClosed;

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(monthDetailProvider(widget.monthId));
              ref.invalidate(unitChargesProvider(widget.monthId));
              ref.invalidate(expensesProvider(widget.monthId));
            },
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                if (isClosed)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: const Text(
                      'این ماه بسته شده است. برای ویرایش ابتدا آن را باز کنید.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.orange),
                    ),
                  ),

                RepaintBoundary(
                  key: _exportKey,
                  child: Container(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Card(
                          color: AppTheme.primary.withOpacity(0.08),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text(
                                  month.title,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _InfoRow('مانده قبلی صندوق', _fmt(month.previousFundBalance)),
                                _InfoRow('مانده فعلی صندوق', _fmt(month.currentFundBalance), bold: true),
                                const Divider(),
                                _InfoRow('شارژ ثابت', _fmt(month.fixedCharge)),
                                _InfoRow('شارژ متغیر', _fmt(month.variableCharge)),
                                _InfoRow('سهم کلی هر واحد', _fmt(month.totalSharePerUnit), bold: true),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            'وضعیت واحدها',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 8),
                        chargesAsync.when(
                          data: (charges) {
                            return Column(
                              children: charges.map((c) {
                                return _UnitChargeTile(
                                  charge: c,
                                  canEdit: !isClosed,
                                  onEditPayment: isClosed
                                      ? null
                                      : () async {
                                          final result = await showDialog<bool>(
                                            context: context,
                                            builder: (_) => EditPaymentDialog(
                                              charge: c,
                                              monthId: widget.monthId,
                                            ),
                                          );
                                          if (result == true) {
                                            ref.invalidate(unitChargesProvider(widget.monthId));
                                          }
                                        },
                                );
                              }).toList(),
                            );
                          },
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (e, _) => Text('خطا: $e'),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'هزینه‌های ماه',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    if (!isClosed)
                      TextButton.icon(
                        onPressed: () async {
                          final complex = await ref.read(currentComplexProvider.future);
                          final result = await showDialog<bool>(
                            context: context,
                            builder: (_) => AddExpenseDialog(
                              monthId: widget.monthId,
                              complexId: complex.id,
                            ),
                          );
                          if (result == true) {
                            ref.invalidate(expensesProvider(widget.monthId));
                            // پیشنهاد محاسبه مجدد
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('هزینه ثبت شد. برای به‌روز کردن سهم‌ها «محاسبه مجدد» را بزنید.'),
                                  action: SnackBarAction(
                                    label: 'محاسبه',
                                    onPressed: _recalculate,
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('هزینه جدید'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                expensesAsync.when(
                  data: (expenses) {
                    if (expenses.isEmpty) {
                      return const Card(
                        child: ListTile(title: Text('هزینه‌ای ثبت نشده')),
                      );
                    }
                    return Column(
                      children: expenses.map((e) {
                        return Card(
                          child: ListTile(
                            title: Text(e.title),
                            subtitle: Text(e.category ?? e.type.name),
                            trailing: Text(
                              _fmt(e.amount),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                  loading: () => const CircularProgressIndicator(),
                  error: (e, _) => Text('خطا: $e'),
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('خطا: $e')),
      ),
    );
  }

  String _fmt(double v) {
    final f = NumberFormat('#,###.##', 'en');
    return '${f.format(v)} هزار';
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _InfoRow(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: bold ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _UnitChargeTile extends StatelessWidget {
  final UnitChargeModel charge;
  final bool canEdit;
  final VoidCallback? onEditPayment;

  const _UnitChargeTile({
    required this.charge,
    required this.canEdit,
    this.onEditPayment,
  });

  @override
  Widget build(BuildContext context) {
    final isDebtor = charge.remainingDebt < -1;
    final color = isDebtor
        ? AppTheme.danger
        : (charge.remainingDebt > 1 ? AppTheme.success : Colors.grey);

    return Card(
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Text(
            '${charge.unitNumber}',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          charge.tenantName?.isNotEmpty == true
              ? charge.tenantName!
              : (charge.ownerName ?? 'واحد ${charge.unitNumber}'),
        ),
        subtitle: Text(
          'مانده: ${_fmt(charge.remainingDebt)}',
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
        trailing: canEdit
            ? IconButton(
                icon: const Icon(Icons.payment, size: 22),
                tooltip: 'ثبت پرداخت',
                onPressed: onEditPayment,
              )
            : null,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              children: [
                _row('شارژ ثابت', charge.fixedCharge),
                _row('شارژ متغیر', charge.variableCharge),
                _row('بدهی قبلی', charge.previousDebt),
                _row('پرداخت شده', charge.paidAmount),
                const Divider(),
                _row('تراز (سهم)', charge.totalShare, bold: true),
                _row('مانده نهایی', charge.remainingDebt, bold: true),
                if (canEdit) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onEditPayment,
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('ثبت / ویرایش پرداخت'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, double value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : null)),
          Text(
            _fmt(value),
            style: TextStyle(fontWeight: bold ? FontWeight.bold : null),
          ),
        ],
      ),
    );
  }

  String _fmt(double v) {
    final f = NumberFormat('#,###.##', 'en');
    return f.format(v);
  }
}
