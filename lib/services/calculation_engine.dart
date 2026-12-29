/// موتور محاسبه شارژ - معادل دقیق فرمول‌های اکسل + منطق VBA

import 'package:uuid/uuid.dart';
import '../data/models/models.dart';

const _uuid = Uuid();

class CalculationEngine {
  double calculateFixedCharge({
    required double baseFixedCharge,
    required String? occupancyFlag,
  }) {
    if (occupancyFlag == null || occupancyFlag.isEmpty || occupancyFlag == '1') {
      return baseFixedCharge / 2;
    }
    return baseFixedCharge;
  }

  double calculateVariableCharge({
    required double baseVariableCharge,
    required String? occupancyFlag,
    double? emptyUnitVariableShare,
  }) {
    if (occupancyFlag == null || occupancyFlag.isEmpty) {
      return 0;
    }
    if (occupancyFlag == '1') {
      final share = emptyUnitVariableShare ?? (baseVariableCharge.abs() / 2);
      return -share.abs();
    }
    return baseVariableCharge;
  }

  UnitChargeModel recalculateUnit({
    required UnitChargeModel charge,
    required double baseFixed,
    required double baseVariable,
    double? emptyVariableShare,
  }) {
    final fixed = calculateFixedCharge(
      baseFixedCharge: baseFixed,
      occupancyFlag: charge.occupancyFlag,
    );
    final variable = calculateVariableCharge(
      baseVariableCharge: baseVariable,
      occupancyFlag: charge.occupancyFlag,
      emptyUnitVariableShare: emptyVariableShare,
    );

    final totalShare = fixed + variable + charge.previousDebt;
    final remaining = charge.previousDebt + fixed + variable + charge.paidAmount;

    return charge.copyWith(
      fixedCharge: fixed,
      variableCharge: variable,
      totalShare: totalShare,
      remainingDebt: remaining,
    );
  }

  double calculateRemainingAfterPayment({
    required double previousDebt,
    required double paidAmount,
  }) {
    return previousDebt + paidAmount;
  }

  Map<String, double> summarizeExpenses(List<ExpenseModel> expenses) {
    double variable = 0;
    double fixed = 0;
    double bills = 0;
    double other = 0;

    for (final e in expenses) {
      switch (e.type) {
        case ExpenseType.variable:
          variable += e.amount;
          break;
        case ExpenseType.fixed:
          fixed += e.amount;
          break;
        case ExpenseType.bill:
          bills += e.amount;
          break;
        case ExpenseType.other:
          other += e.amount;
          break;
      }
    }

    return {
      'variable': variable,
      'fixed': fixed,
      'bills': bills,
      'other': other,
      'total': variable + fixed + bills + other,
      'variableAndBills': variable + bills,
    };
  }

  double calculateBaseVariableCharge({
    required double totalVariableAndBills,
    required int activeUnitCount,
  }) {
    if (activeUnitCount <= 0) return 0;
    return -(totalVariableAndBills / activeUnitCount);
  }

  int countActiveUnits(List<UnitModel> units) {
    return units.where((u) => u.occupancyFlag != '1').length;
  }

  int countAllUnits(List<UnitModel> units) => units.length;

  /// محاسبه مجدد کامل همه واحدهای یک ماه بعد از تغییر هزینه‌ها
  ({
    MonthModel month,
    List<UnitChargeModel> charges,
  }) recalculateFullMonth({
    required MonthModel month,
    required List<UnitChargeModel> charges,
    required List<ExpenseModel> expenses,
    required List<UnitModel> units,
  }) {
    final summary = summarizeExpenses(expenses);
    final activeCount = countActiveUnits(units);
    final allCount = countAllUnits(units);

    // شارژ متغیر فقط از هزینه‌های متغیر + قبوض
    final baseVariable = calculateBaseVariableCharge(
      totalVariableAndBills: summary['variableAndBills']!,
      activeUnitCount: activeCount > 0 ? activeCount : allCount,
    );

    // سهم متغیر برای واحد خالی (نصف)
    final emptyVariable = baseVariable.abs() / 2;

    final updatedCharges = charges.map((c) {
      return recalculateUnit(
        charge: c,
        baseFixed: month.fixedCharge,
        baseVariable: baseVariable,
        emptyVariableShare: emptyVariable,
      );
    }).toList();

    final totalPaid =
        updatedCharges.fold<double>(0, (s, c) => s + c.paidAmount);
    final totalExpenses = summary['total']!;
    final newFund = month.previousFundBalance + totalPaid - totalExpenses;

    final updatedMonth = month.copyWith(
      variableCharge: baseVariable,
      totalSharePerUnit: month.fixedCharge + baseVariable,
      currentFundBalance: newFund,
      updatedAt: DateTime.now(),
    );

    return (month: updatedMonth, charges: updatedCharges);
  }

  ({MonthModel month, List<UnitChargeModel> charges}) createNextMonth({
    required MonthModel previousMonth,
    required List<UnitChargeModel> previousCharges,
    required List<UnitModel> units,
    required String newTitle,
    required int newYear,
    required int newMonthNumber,
    double newFixedCharge = -500,
  }) {
    final newMonthId = _uuid.v4();
    final now = DateTime.now();

    final newMonth = MonthModel(
      id: newMonthId,
      complexId: previousMonth.complexId,
      year: newYear,
      month: newMonthNumber,
      title: newTitle,
      previousFundBalance: previousMonth.currentFundBalance,
      currentFundBalance: previousMonth.currentFundBalance,
      fixedCharge: newFixedCharge,
      variableCharge: 0,
      totalSharePerUnit: newFixedCharge,
      isClosed: false,
      createdAt: now,
    );

    final newCharges = <UnitChargeModel>[];
    for (final prev in previousCharges) {
      final unit = units.firstWhere(
        (u) => u.id == prev.unitId,
        orElse: () => units.firstWhere((u) => u.unitNumber == prev.unitNumber),
      );

      final fixed = calculateFixedCharge(
        baseFixedCharge: newFixedCharge,
        occupancyFlag: unit.occupancyFlag,
      );

      newCharges.add(UnitChargeModel(
        id: _uuid.v4(),
        monthId: newMonthId,
        unitId: unit.id,
        unitNumber: unit.unitNumber,
        ownerName: unit.ownerName,
        tenantName: unit.tenantName,
        occupancyFlag: unit.occupancyFlag,
        fixedCharge: fixed,
        variableCharge: 0,
        previousDebt: prev.remainingDebt,
        paidAmount: 0,
        remainingDebt: prev.remainingDebt,
        totalShare: fixed + prev.remainingDebt,
        createdAt: now,
      ));
    }

    return (month: newMonth, charges: newCharges);
  }

  MonthModel recalculateMonthTotals({
    required MonthModel month,
    required List<UnitChargeModel> charges,
    required List<ExpenseModel> expenses,
  }) {
    final summary = summarizeExpenses(expenses);
    final totalExpenses = summary['total']!;
    final totalPaid = charges.fold<double>(0, (sum, c) => sum + c.paidAmount);
    final newFund = month.previousFundBalance + totalPaid - totalExpenses;

    return month.copyWith(
      currentFundBalance: newFund,
      updatedAt: DateTime.now(),
    );
  }
}
