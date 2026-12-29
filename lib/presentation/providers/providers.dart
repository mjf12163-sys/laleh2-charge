import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';
import '../../data/repositories/complex_repository.dart';
import '../../data/repositories/unit_repository.dart';
import '../../data/repositories/month_repository.dart';
import '../../data/repositories/unit_charge_repository.dart';
import '../../data/repositories/expense_repository.dart';
import '../../data/local/database_helper.dart';
import '../../services/calculation_engine.dart';

// ───────────────────────── Database ─────────────────────────
final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

// ───────────────────────── Repositories ─────────────────────────
final complexRepositoryProvider = Provider<ComplexRepository>((ref) {
  return ComplexRepository();
});

final unitRepositoryProvider = Provider<UnitRepository>((ref) {
  return UnitRepository();
});

final monthRepositoryProvider = Provider<MonthRepository>((ref) {
  return MonthRepository();
});

final unitChargeRepositoryProvider = Provider<UnitChargeRepository>((ref) {
  return UnitChargeRepository();
});

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepository();
});

// ───────────────────────── Services ─────────────────────────
final calculationEngineProvider = Provider<CalculationEngine>((ref) {
  return CalculationEngine();
});

// ───────────────────────── Data Providers ─────────────────────────

/// مجتمع پیش‌فرض (لاله ۲)
final currentComplexProvider = FutureProvider<ComplexModel>((ref) async {
  final repo = ref.watch(complexRepositoryProvider);
  return repo.getDefault();
});

/// لیست واحدهای مجتمع جاری
final unitsProvider = FutureProvider<List<UnitModel>>((ref) async {
  final complex = await ref.watch(currentComplexProvider.future);
  final repo = ref.watch(unitRepositoryProvider);
  return repo.getByComplex(complex.id);
});

/// لیست ماه‌ها (جدیدترین اول)
final monthsProvider = FutureProvider<List<MonthModel>>((ref) async {
  final complex = await ref.watch(currentComplexProvider.future);
  final repo = ref.watch(monthRepositoryProvider);
  return repo.getByComplex(complex.id);
});

/// جزئیات یک ماه خاص
final monthDetailProvider =
    FutureProvider.family<MonthModel?, String>((ref, monthId) async {
  final repo = ref.watch(monthRepositoryProvider);
  return repo.getById(monthId);
});

/// شارژهای واحدهای یک ماه
final unitChargesProvider =
    FutureProvider.family<List<UnitChargeModel>, String>((ref, monthId) async {
  final repo = ref.watch(unitChargeRepositoryProvider);
  return repo.getByMonth(monthId);
});

/// هزینه‌های یک ماه
final expensesProvider =
    FutureProvider.family<List<ExpenseModel>, String>((ref, monthId) async {
  final repo = ref.watch(expenseRepositoryProvider);
  return repo.getByMonth(monthId);
});
