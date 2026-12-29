import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';
import '../providers/providers.dart';

class EditUnitDialog extends ConsumerStatefulWidget {
  final UnitModel unit;

  const EditUnitDialog({super.key, required this.unit});

  @override
  ConsumerState<EditUnitDialog> createState() => _EditUnitDialogState();
}

class _EditUnitDialogState extends ConsumerState<EditUnitDialog> {
  late final TextEditingController _ownerController;
  late final TextEditingController _tenantController;
  late String? _occupancyFlag;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _ownerController = TextEditingController(text: widget.unit.ownerName ?? '');
    _tenantController = TextEditingController(text: widget.unit.tenantName ?? '');
    _occupancyFlag = widget.unit.occupancyFlag;
  }

  @override
  void dispose() {
    _ownerController.dispose();
    _tenantController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final updated = widget.unit.copyWith(
        ownerName: _ownerController.text.trim().isEmpty
            ? null
            : _ownerController.text.trim(),
        tenantName: _tenantController.text.trim().isEmpty
            ? null
            : _tenantController.text.trim(),
        occupancyFlag: _occupancyFlag,
        updatedAt: DateTime.now(),
      );

      final repo = ref.read(unitRepositoryProvider);
      await repo.update(updated);

      ref.invalidate(unitsProvider);

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('اطلاعات واحد ذخیره شد')),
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
      title: Text('ویرایش واحد ${widget.unit.unitNumber}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _ownerController,
              decoration: const InputDecoration(
                labelText: 'نام مالک',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tenantController,
              decoration: const InputDecoration(
                labelText: 'نام مستاجر (در صورت وجود)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              value: _occupancyFlag,
              decoration: const InputDecoration(
                labelText: 'وضعیت اشغال',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: '0', child: Text('مالک ساکن')),
                DropdownMenuItem(value: null, child: Text('مستاجر ساکن')),
                DropdownMenuItem(value: '1', child: Text('واحد خالی')),
              ],
              onChanged: (v) => setState(() => _occupancyFlag = v),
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
