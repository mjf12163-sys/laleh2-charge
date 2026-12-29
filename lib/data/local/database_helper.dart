/// SQLite Database Helper + Seeding of existing Excel data

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';

import '../models/models.dart';
import 'seed_data.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  factory DatabaseHelper() => instance;
  DatabaseHelper._internal();

  static Database? _db;
  static const _dbName = 'laleh2_charge.db';
  static const _dbVersion = 1;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createTables(db);
    await _seedInitialData(db);
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE complexes (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        address TEXT,
        unit_count INTEGER NOT NULL,
        bank_card_number TEXT,
        bank_name TEXT,
        account_holder TEXT,
        is_active INTEGER DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        calculation_profile TEXT DEFAULT 'laleh2_standard'
      )
    ''');

    await db.execute('''
      CREATE TABLE units (
        id TEXT PRIMARY KEY,
        complex_id TEXT NOT NULL,
        unit_number INTEGER NOT NULL,
        owner_name TEXT,
        tenant_name TEXT,
        occupancy_flag TEXT,
        is_active INTEGER DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        FOREIGN KEY (complex_id) REFERENCES complexes (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE months (
        id TEXT PRIMARY KEY,
        complex_id TEXT NOT NULL,
        year INTEGER NOT NULL,
        month INTEGER NOT NULL,
        title TEXT NOT NULL,
        previous_fund_balance REAL DEFAULT 0,
        current_fund_balance REAL DEFAULT 0,
        fixed_charge REAL DEFAULT -500,
        variable_charge REAL DEFAULT 0,
        total_share_per_unit REAL DEFAULT 0,
        notes TEXT,
        is_closed INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        FOREIGN KEY (complex_id) REFERENCES complexes (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE unit_charges (
        id TEXT PRIMARY KEY,
        month_id TEXT NOT NULL,
        unit_id TEXT NOT NULL,
        unit_number INTEGER NOT NULL,
        owner_name TEXT,
        tenant_name TEXT,
        occupancy_flag TEXT,
        fixed_charge REAL DEFAULT 0,
        variable_charge REAL DEFAULT 0,
        previous_debt REAL DEFAULT 0,
        paid_amount REAL DEFAULT 0,
        remaining_debt REAL DEFAULT 0,
        total_share REAL DEFAULT 0,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        FOREIGN KEY (month_id) REFERENCES months (id),
        FOREIGN KEY (unit_id) REFERENCES units (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY,
        month_id TEXT NOT NULL,
        complex_id TEXT NOT NULL,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        category TEXT,
        notes TEXT,
        expense_date TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        FOREIGN KEY (month_id) REFERENCES months (id),
        FOREIGN KEY (complex_id) REFERENCES complexes (id)
      )
    ''');
  }

  Future<void> _seedInitialData(Database db) async {
    debugPrint('Seeding initial data from Excel...');

    final complex = ComplexModel.laleh2();
    await db.insert('complexes', complex.toMap());

    for (final unit in SeedData.units) {
      await db.insert('units', unit.toMap());
    }

    for (final month in SeedData.months) {
      await db.insert('months', month.toMap());
    }

    for (final c in SeedData.abanCharges) {
      await db.insert('unit_charges', c.toMap());
    }
    for (final c in SeedData.azarCharges) {
      await db.insert('unit_charges', c.toMap());
    }
    for (final c in SeedData.dayCharges) {
      await db.insert('unit_charges', c.toMap());
    }

    for (final e in SeedData.expenses) {
      await db.insert('expenses', e.toMap());
    }

    debugPrint('Seed completed successfully.');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future schema migrations for multi-complex patches etc.
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _db = null;
  }

  /// Development helper: wipe and re-seed
  Future<void> resetDatabase() async {
    final db = await database;
    await db.delete('expenses');
    await db.delete('unit_charges');
    await db.delete('months');
    await db.delete('units');
    await db.delete('complexes');
    await _seedInitialData(db);
  }
}
