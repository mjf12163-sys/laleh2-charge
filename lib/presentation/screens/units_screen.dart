import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../providers/providers.dart';
import '../widgets/edit_unit_dialog.dart';

class UnitsScreen extends ConsumerWidget {
  const UnitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unitsAsync = ref.watch(unitsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('واحدها و ساکنین'),
      ),
      body: unitsAsync.when(
        data: (units) {
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: units.length,
            itemBuilder: (context, index) {
              final u = units[index];
              final isEmpty = u.occupancyFlag == '1';
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isEmpty
                        ? Colors.orange.withOpacity(0.2)
                        : AppTheme.primary.withOpacity(0.15),
                    child: Text(
                      '${u.unitNumber}',
                      style: TextStyle(
                        color: isEmpty ? Colors.orange : AppTheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(u.ownerName ?? '—'),
                  subtitle: Text(
                    u.tenantName != null && u.tenantName!.isNotEmpty
                        ? 'مستاجر: ${u.tenantName}'
                        : (isEmpty ? 'واحد خالی' : 'مالک ساکن'),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isEmpty)
                        const Chip(
                          label: Text('خالی', style: TextStyle(fontSize: 11)),
                          backgroundColor: Colors.orangeAccent,
                          visualDensity: VisualDensity.compact,
                        ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: () async {
                          final result = await showDialog<bool>(
                            context: context,
                            builder: (_) => EditUnitDialog(unit: u),
                          );
                          if (result == true) {
                            ref.invalidate(unitsProvider);
                          }
                        },
                      ),
                    ],
                  ),
                  onTap: () async {
                    final result = await showDialog<bool>(
                      context: context,
                      builder: (_) => EditUnitDialog(unit: u),
                    );
                    if (result == true) {
                      ref.invalidate(unitsProvider);
                    }
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('خطا: $e')),
      ),
    );
  }
}
