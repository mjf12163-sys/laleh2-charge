import '../local/database_helper.dart';
import '../models/models.dart';

class UnitRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<UnitModel>> getByComplex(String complexId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'units',
      where: 'complex_id = ? AND is_active = 1',
      whereArgs: [complexId],
      orderBy: 'unit_number ASC',
    );
    return maps.map((m) => UnitModel.fromMap(m)).toList();
  }

  Future<UnitModel?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query('units', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return UnitModel.fromMap(maps.first);
  }

  Future<void> update(UnitModel unit) async {
    final db = await _dbHelper.database;
    await db.update(
      'units',
      unit.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [unit.id],
    );
  }

  Future<void> insert(UnitModel unit) async {
    final db = await _dbHelper.database;
    await db.insert('units', unit.toMap());
  }
}
