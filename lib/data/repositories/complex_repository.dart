import '../local/database_helper.dart';
import '../models/models.dart';

class ComplexRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<ComplexModel?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query('complexes', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return ComplexModel.fromMap(maps.first);
  }

  Future<List<ComplexModel>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query('complexes', orderBy: 'name');
    return maps.map((m) => ComplexModel.fromMap(m)).toList();
  }

  Future<ComplexModel> getDefault() async {
    final complex = await getById('laleh2');
    return complex ?? ComplexModel.laleh2();
  }
}
