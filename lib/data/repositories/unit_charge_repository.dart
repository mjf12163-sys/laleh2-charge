import '../local/database_helper.dart';
import '../models/models.dart';

class UnitChargeRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<UnitChargeModel>> getByMonth(String monthId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'unit_charges',
      where: 'month_id = ?',
      whereArgs: [monthId],
      orderBy: 'unit_number ASC',
    );
    return maps.map((m) => UnitChargeModel.fromMap(m)).toList();
  }

  Future<UnitChargeModel?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query('unit_charges', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return UnitChargeModel.fromMap(maps.first);
  }

  Future<void> update(UnitChargeModel charge) async {
    final db = await _dbHelper.database;
    await db.update(
      'unit_charges',
      charge.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [charge.id],
    );
  }

  Future<void> insert(UnitChargeModel charge) async {
    final db = await _dbHelper.database;
    await db.insert('unit_charges', charge.toMap());
  }

  Future<void> insertAll(List<UnitChargeModel> charges) async {
    final db = await _dbHelper.database;
    final batch = db.batch();
    for (final c in charges) {
      batch.insert('unit_charges', c.toMap());
    }
    await batch.commit(noResult: true);
  }
}
