import '../local/database_helper.dart';
import '../models/models.dart';

class ExpenseRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<ExpenseModel>> getByMonth(String monthId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'expenses',
      where: 'month_id = ?',
      whereArgs: [monthId],
      orderBy: 'expense_date ASC',
    );
    return maps.map((m) => ExpenseModel.fromMap(m)).toList();
  }

  Future<void> insert(ExpenseModel expense) async {
    final db = await _dbHelper.database;
    await db.insert('expenses', expense.toMap());
  }

  Future<void> update(ExpenseModel expense) async {
    final db = await _dbHelper.database;
    await db.update(
      'expenses',
      expense.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await _dbHelper.database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }
}
