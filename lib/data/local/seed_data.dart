/// Seed / Migration of existing Excel data into the database.
/// Contains real data extracted from Aban05, Azar05, day05 sheets.

import 'package:uuid/uuid.dart';
import '../models/models.dart';

const _uuid = Uuid();

class SeedData {
  static const complexId = 'laleh2';

  // ───────────────────────── Units (static) ─────────────────────────
  static List<UnitModel> get units {
    final now = DateTime(2025, 8, 1);
    final data = <Map<String, dynamic>>[
      {'n': 1, 'owner': 'کشاورز', 'tenant': null, 'flag': '0'},
      {'n': 2, 'owner': 'احمدی', 'tenant': 'آلبوغبیش', 'flag': null},
      {'n': 3, 'owner': 'باران پور', 'tenant': null, 'flag': '0'},
      {'n': 4, 'owner': 'جلیلیان', 'tenant': null, 'flag': '0'},
      {'n': 5, 'owner': 'کاویانی', 'tenant': null, 'flag': '0'},
      {'n': 6, 'owner': 'افصحی', 'tenant': null, 'flag': '0'},
      {'n': 7, 'owner': 'ساکی', 'tenant': null, 'flag': '0'},
      {'n': 8, 'owner': 'قاسمی فر', 'tenant': 'زرگانی', 'flag': null},
      {'n': 9, 'owner': 'مرعشی', 'tenant': null, 'flag': '1'}, // خالی
      {'n': 10, 'owner': 'سواری', 'tenant': 'باویر', 'flag': null},
      {'n': 11, 'owner': 'آوازه', 'tenant': null, 'flag': '0'},
      {'n': 12, 'owner': 'جویجری', 'tenant': 'عزیزی', 'flag': null},
      {'n': 13, 'owner': 'اوراضی', 'tenant': 'رزم پا', 'flag': null},
      {'n': 14, 'owner': 'سوالی', 'tenant': 'زرگانی', 'flag': null},
      {'n': 15, 'owner': 'لفطه', 'tenant': 'سعیدیان', 'flag': null},
      {'n': 16, 'owner': 'طرفی', 'tenant': 'سواری', 'flag': null},
    ];

    return data.map((d) {
      return UnitModel(
        id: 'unit_${d['n']}',
        complexId: complexId,
        unitNumber: d['n'] as int,
        ownerName: d['owner'] as String?,
        tenantName: d['tenant'] as String?,
        occupancyFlag: d['flag'] as String?,
        createdAt: now,
      );
    }).toList();
  }

  // ───────────────────────── Months ─────────────────────────
  static List<MonthModel> get months {
    final now = DateTime.now();
    return [
      // آبان ۱۴۰۵ → صورت‌حساب برای آذر
      MonthModel(
        id: 'aban05',
        complexId: complexId,
        year: 1405,
        month: 8, // آبان
        title: 'آبان ۱۴۰۵',
        previousFundBalance: 33750,
        currentFundBalance: 42987,
        fixedCharge: -500,
        variableCharge: -375.5,
        totalSharePerUnit: -875.5,
        notes: 'صورت حساب هزینه ها و سهم شارژ هر واحد برای آذر ماه ۱۴۰۵',
        isClosed: true,
        createdAt: DateTime(2025, 11, 1),
      ),
      // آذر ۱۴۰۵ → صورت‌حساب برای دی
      MonthModel(
        id: 'azar05',
        complexId: complexId,
        year: 1405,
        month: 9, // آذر
        title: 'آذر ۱۴۰۵',
        previousFundBalance: 42987,
        currentFundBalance: 44836, // approx from sheet
        fixedCharge: -500,
        variableCharge: -100.866666666667,
        totalSharePerUnit: -600.866666666667,
        notes: 'صورت حساب هزینه ها و سهم شارژ هر واحد برای دی ماه ۱۴۰۵',
        isClosed: true,
        createdAt: DateTime(2025, 12, 1),
      ),
      // دی ۱۴۰۵ → صورت‌حساب برای بهمن
      MonthModel(
        id: 'day05',
        complexId: complexId,
        year: 1405,
        month: 10, // دی
        title: 'دی ۱۴۰۵',
        previousFundBalance: 45836, // from sheet (slightly different)
        currentFundBalance: 47317,
        fixedCharge: -500,
        variableCharge: 0,
        totalSharePerUnit: -500,
        notes: 'صورت حساب هزینه ها و سهم شارژ هر واحد برای بهمن ماه ۱۴۰۵',
        isClosed: false,
        createdAt: DateTime(2026, 1, 1),
      ),
    ];
  }

  // ───────────────────────── Unit Charges (Aban05) ─────────────────────────
  static List<UnitChargeModel> get abanCharges {
    final monthId = 'aban05';
    final created = DateTime(2025, 11, 15);

    // Data from Excel: fixed, variable, previousDebt(H), totalShare(J), paid, remaining
    final rows = [
      // unit, flag, owner, tenant, fixed, var, prevDebt(H), total(J), paid, remain
      [1, '0', 'کشاورز', null, -500.0, -375.5, 1117.0, 241.5, 2000.0, 1117.0],
      [2, null, 'احمدی', 'آلبوغبیش', -500.0, -375.5, 0.0, -875.5, 435.0, 0.0],
      [3, '0', 'باران پور', null, -500.0, -375.5, -4033.0, -4908.5, 3000.0, -4033.0],
      [4, '0', 'جلیلیان', null, -500.0, -375.5, 17.0, -858.5, 400.0, 17.0],
      [5, '0', 'کاویانی', null, -500.0, -375.5, 37.0, -838.5, 500.0, 37.0],
      [6, '0', 'افصحی', null, -500.0, -375.5, 456.0, -419.5, 1300.0, 456.0],
      [7, '0', 'ساکی', null, -500.0, -375.5, -499.0, -1374.5, 0.0, -499.0],
      [8, null, 'قاسمی فر', 'زرگانی', -500.0, -375.5, 72.0, -803.5, 1200.0, 72.0],
      [9, '1', 'مرعشی', null, -250.0, -137.5, -4663.0, -5050.5, 0.0, -4663.0],
      [10, null, 'سواری', 'باویر', -500.0, -375.5, 0.0, -875.5, 500.0, 0.0],
      [11, '0', 'آوازه', null, -500.0, -375.5, 12.0, -863.5, 1700.0, 12.0],
      [12, null, 'جویجری', 'عزیزی', -500.0, -375.5, 26.0, -849.5, 2700.0, 26.0],
      [13, null, 'اوراضی', 'رزم پا', -500.0, -375.5, -937.0, -1812.5, 0.0, -937.0],
      [14, null, 'سوالی', 'زرگانی', -500.0, -375.5, 12.0, -863.5, 500.0, 12.0],
      [15, null, 'لفطه', 'سعیدیان', -500.0, -375.5, -428.0, -1303.5, 0.0, -428.0],
      [16, null, 'طرفی', 'سواری', -500.0, -375.5, 0.0, -875.5, 3177.0, 0.0],
    ];

    return rows.map((r) {
      final n = r[0] as int;
      return UnitChargeModel(
        id: 'charge_aban_$n',
        monthId: monthId,
        unitId: 'unit_$n',
        unitNumber: n,
        occupancyFlag: r[1] as String?,
        ownerName: r[2] as String?,
        tenantName: r[3] as String?,
        fixedCharge: r[4] as double,
        variableCharge: r[5] as double,
        previousDebt: r[6] as double,
        totalShare: r[7] as double,
        paidAmount: r[8] as double,
        remainingDebt: r[9] as double,
        createdAt: created,
      );
    }).toList();
  }

  // ───────────────────────── Unit Charges (Azar05) ─────────────────────────
  static List<UnitChargeModel> get azarCharges {
    final monthId = 'azar05';
    final created = DateTime(2025, 12, 15);

    final rows = [
      [1, '0', 'کشاورز', null, -500.0, -100.866666666667, -352.5, -953.366666666667, -594.0, -352.5],
      [2, null, 'احمدی', 'آلبوغبیش', -500.0, -100.866666666667, -375.5, -976.366666666667, 500.0, -375.5],
      [3, '0', 'باران پور', null, -500.0, -100.866666666667, -4908.5, -5509.36666666667, 0.0, -4908.5],
      [4, '0', 'جلیلیان', null, -500.0, -100.866666666667, 1.5, -599.366666666667, 860.0, 1.5],
      [5, '0', 'کاویانی', null, -500.0, -100.866666666667, 11.5, -589.366666666667, 850.0, 11.5],
      [6, '0', 'افصحی', null, -500.0, -100.866666666667, 580.5, -20.3666666666667, 1000.0, 580.5],
      [7, '0', 'ساکی', null, -500.0, -100.866666666667, 0.0, -600.866666666667, 1374.5, 0.0],
      [8, null, 'قاسمی فر', 'زرگانی', -500.0, -100.866666666667, -803.5, -1404.36666666667, 0.0, -803.5],
      [9, '1', 'مرعشی', null, -250.0, 0.0, -6644.5, -6894.5, -1594.0, -6644.5], // special payment?
      [10, null, 'سواری', 'باویر', -500.0, -100.866666666667, 124.5, -476.366666666667, 1000.0, 124.5],
      [11, '0', 'آوازه', null, -500.0, -100.866666666667, -863.5, -1464.36666666667, 0.0, -863.5],
      [12, null, 'جویجری', 'عزیزی', -500.0, -100.866666666667, -849.5, -1450.36666666667, 0.0, -849.5],
      [13, null, 'اوراضی', 'رزم پا', -500.0, -100.866666666667, -862.5, -1463.36666666667, 950.0, -862.5],
      [14, null, 'سوالی', 'زرگانی', -500.0, -100.866666666667, -863.5, -1464.36666666667, 0.0, -863.5],
      [15, null, 'لفطه', 'سعیدیان', -500.0, -100.866666666667, -1303.5, -1904.36666666667, 0.0, -1303.5],
      [16, null, 'طرفی', 'سواری', -500.0, -100.866666666667, 0.0, -600.866666666667, 875.5, 0.0],
    ];

    return rows.map((r) {
      final n = r[0] as int;
      return UnitChargeModel(
        id: 'charge_azar_$n',
        monthId: monthId,
        unitId: 'unit_$n',
        unitNumber: n,
        occupancyFlag: r[1] as String?,
        ownerName: r[2] as String?,
        tenantName: r[3] as String?,
        fixedCharge: r[4] as double,
        variableCharge: r[5] as double,
        previousDebt: r[6] as double,
        totalShare: r[7] as double,
        paidAmount: r[8] as double,
        remainingDebt: r[9] as double,
        createdAt: created,
      );
    }).toList();
  }

  // ───────────────────────── Unit Charges (Day05) ─────────────────────────
  static List<UnitChargeModel> get dayCharges {
    final monthId = 'day05';
    final created = DateTime(2026, 1, 10);

    final rows = [
      [1, '0', 'کشاورز', null, -500.0, 0.0, 546.633333333333, 46.6333333333333, 1500.0, 546.633333333333],
      [2, null, 'احمدی', 'آلبوغبیش', -500.0, 0.0, -976.366666666667, -1476.36666666667, 0.0, -976.366666666667],
      [3, '0', 'باران پور', null, -500.0, 0.0, -5509.36666666667, -6009.36666666667, 0.0, -5509.36666666667],
      [4, '0', 'جلیلیان', null, -500.0, 0.0, 0.633333333333326, -499.366666666667, 600.0, 0.633333333333326],
      [5, '0', 'کاویانی', null, -500.0, 0.0, 16.6333333333333, -483.366666666667, 606.0, 16.6333333333333],
      [6, '0', 'افصحی', null, -500.0, 0.0, -20.3666666666667, -520.366666666667, 0.0, -20.3666666666667],
      [7, '0', 'ساکی', null, -500.0, 0.0, -600.866666666667, -1100.86666666667, 0.0, -600.866666666667],
      [8, null, 'قاسمی فر', 'زرگانی', -500.0, 0.0, -1404.36666666667, -1904.36666666667, 0.0, -1404.36666666667],
      [9, '1', 'مرعشی', null, -250.0, 0.0, -6894.5, -7144.5, 0.0, -6894.5],
      [10, null, 'سواری', 'باویر', -500.0, 0.0, -476.366666666667, -976.366666666667, 0.0, -476.366666666667],
      [11, '0', 'آوازه', null, -500.0, 0.0, -1464.36666666667, -1964.36666666667, 0.0, -1464.36666666667],
      [12, null, 'جویجری', 'عزیزی', -500.0, 0.0, -1450.36666666667, -1950.36666666667, 0.0, -1450.36666666667],
      [13, null, 'اوراضی', 'رزم پا', -500.0, 0.0, -588.366666666667, -1088.36666666667, 875.0, -588.366666666667],
      [14, null, 'سوالی', 'زرگانی', -500.0, 0.0, -1464.36666666667, -1964.36666666667, 0.0, -1464.36666666667],
      [15, null, 'لفطه', 'سعیدیان', -500.0, 0.0, -1904.36666666667, -2404.36666666667, 0.0, -1904.36666666667],
      [16, null, 'طرفی', 'سواری', -500.0, 0.0, -600.866666666667, -1100.86666666667, 0.0, -600.866666666667],
    ];

    return rows.map((r) {
      final n = r[0] as int;
      return UnitChargeModel(
        id: 'charge_day_$n',
        monthId: monthId,
        unitId: 'unit_$n',
        unitNumber: n,
        occupancyFlag: r[1] as String?,
        ownerName: r[2] as String?,
        tenantName: r[3] as String?,
        fixedCharge: r[4] as double,
        variableCharge: r[5] as double,
        previousDebt: r[6] as double,
        totalShare: r[7] as double,
        paidAmount: r[8] as double,
        remainingDebt: r[9] as double,
        createdAt: created,
      );
    }).toList();
  }

  // ───────────────────────── Expenses ─────────────────────────
  static List<ExpenseModel> get expenses {
    final list = <ExpenseModel>[];

    // Aban expenses
    list.addAll([
      ExpenseModel(
        id: 'exp_aban_1',
        monthId: 'aban05',
        complexId: complexId,
        title: 'تعمیر بورد جک‌های مجتمع',
        amount: 800,
        type: ExpenseType.variable,
        category: 'تعمیرات',
        expenseDate: DateTime(2025, 11, 5),
        createdAt: DateTime(2025, 11, 5),
      ),
      ExpenseModel(
        id: 'exp_aban_2',
        monthId: 'aban05',
        complexId: complexId,
        title: 'خرید شناور آسانسوری برای منبع آب',
        amount: 1400,
        type: ExpenseType.variable,
        category: 'تاسیسات',
        expenseDate: DateTime(2025, 11, 8),
        createdAt: DateTime(2025, 11, 8),
      ),
      ExpenseModel(
        id: 'exp_aban_3',
        monthId: 'aban05',
        complexId: complexId,
        title: 'خرید چراغ سنسور دار برای طبقه اول',
        amount: 1000,
        type: ExpenseType.fixed,
        category: 'تاسیسات',
        expenseDate: DateTime(2025, 11, 10),
        createdAt: DateTime(2025, 11, 10),
      ),
      ExpenseModel(
        id: 'exp_aban_4',
        monthId: 'aban05',
        complexId: complexId,
        title: 'قبض آب ۱۰۱۹',
        amount: 3070,
        type: ExpenseType.bill,
        category: 'آب',
        expenseDate: DateTime(2025, 11, 12),
        createdAt: DateTime(2025, 11, 12),
      ),
      ExpenseModel(
        id: 'exp_aban_5',
        monthId: 'aban05',
        complexId: complexId,
        title: 'قبض آب ۱۰۱۴',
        amount: 500,
        type: ExpenseType.bill,
        category: 'آب',
        expenseDate: DateTime(2025, 11, 12),
        createdAt: DateTime(2025, 11, 12),
      ),
      ExpenseModel(
        id: 'exp_aban_6',
        monthId: 'aban05',
        complexId: complexId,
        title: 'نظافت ۲ آبان',
        amount: 500,
        type: ExpenseType.fixed,
        category: 'نظافت',
        expenseDate: DateTime(2025, 11, 2),
        createdAt: DateTime(2025, 11, 2),
      ),
      ExpenseModel(
        id: 'exp_aban_7',
        monthId: 'aban05',
        complexId: complexId,
        title: 'نظافت ۲۳ آبان',
        amount: 500,
        type: ExpenseType.fixed,
        category: 'نظافت',
        expenseDate: DateTime(2025, 11, 23),
        createdAt: DateTime(2025, 11, 23),
      ),
      ExpenseModel(
        id: 'exp_aban_8',
        monthId: 'aban05',
        complexId: complexId,
        title: 'کارمزد انتقال وجه',
        amount: 5,
        type: ExpenseType.other,
        category: 'کارمزد',
        expenseDate: DateTime(2025, 11, 15),
        createdAt: DateTime(2025, 11, 15),
      ),
    ]);

    // Azar expenses
    list.addAll([
      ExpenseModel(
        id: 'exp_azar_1',
        monthId: 'azar05',
        complexId: complexId,
        title: 'قبض آب ۱۰۱۹',
        amount: 1045,
        type: ExpenseType.bill,
        category: 'آب',
        expenseDate: DateTime(2025, 12, 10),
        createdAt: DateTime(2025, 12, 10),
      ),
      ExpenseModel(
        id: 'exp_azar_2',
        monthId: 'azar05',
        complexId: complexId,
        title: 'قبض آب ۱۰۱۴',
        amount: 468,
        type: ExpenseType.bill,
        category: 'آب',
        expenseDate: DateTime(2025, 12, 10),
        createdAt: DateTime(2025, 12, 10),
      ),
      ExpenseModel(
        id: 'exp_azar_3',
        monthId: 'azar05',
        complexId: complexId,
        title: 'نظافت ماهیانه',
        amount: 500,
        type: ExpenseType.fixed,
        category: 'نظافت',
        expenseDate: DateTime(2025, 12, 5),
        createdAt: DateTime(2025, 12, 5),
      ),
      ExpenseModel(
        id: 'exp_azar_4',
        monthId: 'azar05',
        complexId: complexId,
        title: 'نظافت',
        amount: 500,
        type: ExpenseType.fixed,
        category: 'نظافت',
        expenseDate: DateTime(2025, 12, 20),
        createdAt: DateTime(2025, 12, 20),
      ),
    ]);

    // Day expenses
    list.addAll([
      ExpenseModel(
        id: 'exp_day_1',
        monthId: 'day05',
        complexId: complexId,
        title: 'خرید لوازم شستشو',
        amount: 500,
        type: ExpenseType.fixed,
        category: 'لوازم',
        expenseDate: DateTime(2026, 1, 5),
        createdAt: DateTime(2026, 1, 5),
      ),
      ExpenseModel(
        id: 'exp_day_2',
        monthId: 'day05',
        complexId: complexId,
        title: 'نظافت ۴ دی',
        amount: 1000,
        type: ExpenseType.fixed,
        category: 'نظافت',
        expenseDate: DateTime(2026, 1, 4),
        createdAt: DateTime(2026, 1, 4),
      ),
    ]);

    return list;
  }
}
