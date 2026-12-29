import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/models/models.dart';
import '../../data/repositories/unit_charge_repository.dart';
import '../../services/calculation_engine.dart';
import '../providers/providers.dart';

class EditPaymentDialog extends ConsumerStatefulWidget {
  final UnitChargeModel charge;
  final String monthId;

  const EditPaymentDialog({
    super.key,
    required this.charge,
    required this.monthId,
  });

  @override
  ConsumerState<EditPaymentDialog> createState() => _EditPaymentDialogState();
}

class _EditPaymentDialogState extends ConsumerState<EditPaymentDialog> {
  late final TextEditingController _paidController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _paidController = TextEditingController(
      text: widget.charge.paidAmount == 0
          ? ''
          : widget.charge.paidAmount.toStringAsFixed(
              widget.charge.paidAmount.truncateToDouble() == widget.charge.paidAmount ? 0 : 2,
            ),
    );
  }

  @override
  void dispose() {
    _paidController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final paid = double.tryParse(_paidController.text.replaceAll(',', '')) ?? 0;
    setState(() => _saving = true);

    try {
      final engine = ref.read(calculationEngineProvider);
      final newRemaining = engine.calculateRemainingAfterPayment(
        previousDebt: widget.charge.previousDebt,
        paidAmount: paid,
      );

      // Also recalculate totalShare (fixed + variable + previousDebt)
      final totalShare = widget.charge.fixedCharge +
          widget.charge.variableCharge +
          widget.charge.previousDebt;

      final updated = widget.charge.copyWith(
        paidAmount: paid,
        remainingDebt: newRemaining,
        totalShare: totalShare,
        updatedAt: DateTime.now(),
      );

      final repo = ref.read(unitChargeRepositoryProvider);
      await repo.update(updated);

      // Invalidate providers
      ref.invalidate(unitChargesProvider(widget.monthId));
      ref.invalidate(monthsProvider);

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('پرداخت با موفقیت ثبت شد')),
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
    final c = widget.charge;
    final fmt = NumberFormat('#,###.##', 'en');

    return AlertDialog(
      title: Text('ثبت پرداخت - واحد ${c.unitNumber}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('مالک: ${c.ownerName ?? '—'}'),
            if (c.tenantName != null && c.tenantName!.isNotEmpty)
              Text('مستاجر: ${c.tenantName}'),
            const SizedBox(height: 12),
            Text('بدهی قبلی: ${fmt.format(c.previousDebt)} هزار تومان'),
            Text('شارژ ثابت: ${fmt.format(c.fixedCharge)}'),
            Text('شارژ متغیر: ${fmt.format(c.variableCharge)}'),
            const Divider(),
            const SizedBox(height: 8),
            TextField(
              controller: _paidController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.-]')),
              ],
              decoration: const InputDecoration(
                labelText: 'مبلغ پرداختی (هزار تومان)',
                hintText: 'مثلاً 500',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 8),
            Text(
              'مانده بعد از پرداخت = بدهی قبلی + پرداخت',
              style: Theme.of(context).textTheme.bodySmall,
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
