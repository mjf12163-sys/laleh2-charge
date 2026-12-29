import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تنظیمات'),
      ),
      body: ListView(
        children: [
          const ListTile(
            title: Text('اطلاعات مجتمع'),
            subtitle: Text(AppConstants.defaultComplexName),
            leading: Icon(Icons.apartment),
          ),
          const Divider(),
          ListTile(
            title: const Text('شماره کارت'),
            subtitle: const Text(AppConstants.bankCardNumber),
            leading: const Icon(Icons.credit_card),
            onTap: () {},
          ),
          ListTile(
            title: const Text('بانک'),
            subtitle: Text('${AppConstants.bankName} - ${AppConstants.accountHolder}'),
            leading: const Icon(Icons.account_balance),
          ),
          const Divider(),
          const ListTile(
            title: Text('پشتیبانی چند مجتمع'),
            subtitle: Text('در نسخه‌های بعدی فعال می‌شود'),
            leading: Icon(Icons.business),
          ),
          const ListTile(
            title: Text('نسخه برنامه'),
            subtitle: Text('1.0.0 (اسکلت اولیه)'),
            leading: Icon(Icons.info_outline),
          ),
        ],
      ),
    );
  }
}
