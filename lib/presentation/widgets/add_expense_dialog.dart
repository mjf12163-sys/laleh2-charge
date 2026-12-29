import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/models.dart';
import '../providers/providers.dart';

class AddExpenseDialog extends ConsumerStatefulWidget {
  final String monthId;
  final String complexId;

  const AddExpenseDialog({
    super.key,
    required this.monthId,
    required this.complexId,
  });

  @override
  ConsumerState<AddExpenseDialog> createState() => _AddExpenseDialogState();
}

class _AddExpenseDialogState extends ConsumerState<AddExpenseDialog> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();
  ExpenseType _type = ExpenseType.fixed;
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final amount = double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0;

    if (title.isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('عنوان و مبلغ معتبر وارد کنید')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final expense = ExpenseModel(
        id: const Uuid().v4(),
        monthId: widget.monthId,
        complexId: widget.complexId,
        title: title,
        amount: amount,
        type: _type,
        category: _categoryController.text.trim().isEmpty
            ? null
            : _categoryController.text.trim(),
        expenseDate: DateTime.now(),
        createdAt: DateTime.now(),
      );

      final repo = ref.read(expenseRepositoryProvider);
      await repo.insert(expense);

      ref.invalidate(expensesProvider(widget.monthId));
      ref.invalidate(monthsProvider);

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('هزینه با موفقیت ثبت شد')),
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
      title: const Text('ثبت هزینه جدید'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'عنوان هزینه',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
              ],
              decoration: const InputDecoration(
                labelText: 'مبلغ (هزار تومان)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ExpenseType>(
              value: _type,
              decoration: const InputDecoration(
                labelText: 'نوع هزینه',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: ExpenseType.fixed, child: Text('ثابت (نظافت، آسانسور...)')),
                DropdownMenuItem(value: ExpenseType.variable, child: Text('متغیر (تعمیرات مشاعات)')),
                DropdownMenuItem(value: ExpenseType.bill, child: Text('قبض (آب، برق، گاز)')),
                DropdownMenuItem(value: ExpenseType.other, child: Text('سایر')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _type = v);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _categoryController,
              decoration: const InputDecoration(
                labelText: 'دسته‌بندی (اختیاری)',
                border: OutlineInputBorder(),
              ),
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
              : const Text('ذخیره'),
        ),
      ],
    );
  }
}
