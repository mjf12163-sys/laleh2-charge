import '../local/database_helper.dart';
import '../models/models.dart';

class MonthRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<MonthModel>> getByComplex(String complexId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'months',
      where: 'complex_id = ?',
      whereArgs: [complexId],
      orderBy: 'year DESC, month DESC',
    );
    return maps.map((m) => MonthModel.fromMap(m)).toList();
  }

  Future<MonthModel?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query('months', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return MonthModel.fromMap(maps.first);
  }

  Future<void> insert(MonthModel month) async {
    final db = await _dbHelper.database;
    await db.insert('months', month.toMap());
  }

  Future<void> update(MonthModel month) async {
    final db = await _dbHelper.database;
    await db.update(
      'months',
      month.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [month.id],
    );
  }
}
