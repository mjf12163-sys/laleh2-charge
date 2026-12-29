import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/models.dart';
import '../providers/providers.dart';

class CreateMonthDialog extends ConsumerStatefulWidget {
  final MonthModel previousMonth;
  final List<UnitChargeModel> previousCharges;
  final List<UnitModel> units;

  const CreateMonthDialog({
    super.key,
    required this.previousMonth,
    required this.previousCharges,
    required this.units,
  });

  @override
  ConsumerState<CreateMonthDialog> createState() => _CreateMonthDialogState();
}

class _CreateMonthDialogState extends ConsumerState<CreateMonthDialog> {
  final _titleController = TextEditingController();
  int _year = 1405;
  int _month = 11;
  double _fixedCharge = -500;
  bool _saving = false;

  static const _monthNames = [
    '', 'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
    'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند',
  ];

  @override
  void initState() {
    super.initState();
    // Suggest next month
    final prev = widget.previousMonth;
    _year = prev.month == 12 ? prev.year + 1 : prev.year;
    _month = prev.month == 12 ? 1 : prev.month + 1;
    _titleController.text = '${_monthNames[_month]} $_year';
    _fixedCharge = prev.fixedCharge;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    setState(() => _saving = true);

    try {
      final engine = ref.read(calculationEngineProvider);
      final result = engine.createNextMonth(
        previousMonth: widget.previousMonth,
        previousCharges: widget.previousCharges,
        units: widget.units,
        newTitle: title,
        newYear: _year,
        newMonthNumber: _month,
        newFixedCharge: _fixedCharge,
      );

      final monthRepo = ref.read(monthRepositoryProvider);
      final chargeRepo = ref.read(unitChargeRepositoryProvider);

      await monthRepo.insert(result.month);
      await chargeRepo.insertAll(result.charges);

      ref.invalidate(monthsProvider);

      if (mounted) {
        Navigator.pop(context, result.month.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ماه «$title» با موفقیت ایجاد شد')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('ایجاد ماه جدید'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'بر اساس ماه: ${widget.previousMonth.title}\n'
              'بدهی‌های باقی‌مانده به ماه جدید منتقل می‌شوند.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'عنوان ماه',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _month,
                    decoration: const InputDecoration(
                      labelText: 'ماه',
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(12, (i) {
                      final m = i + 1;
                      return DropdownMenuItem(
                        value: m,
                        child: Text(_monthNames[m]),
                      );
                    }),
                    onChanged: (v) {
                      if (v != null) {
                        setState(() {
                          _month = v;
                          _titleController.text = '${_monthNames[v]} $_year';
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: '$_year',
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'سال',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) {
                      final y = int.tryParse(v);
                      if (y != null) {
                        setState(() {
                          _year = y;
                          _titleController.text = '${_monthNames[_month]} $y';
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _fixedCharge.toStringAsFixed(0),
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: const InputDecoration(
                labelText: 'شارژ ثابت (هزار تومان)',
                border: OutlineInputBorder(),
                helperText: 'معمولاً -500',
              ),
              onChanged: (v) {
                final n = double.tryParse(v);
                if (n != null) _fixedCharge = n;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('انصراف'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('ایجاد ماه'),
        ),
      ],
    );
  }
}
