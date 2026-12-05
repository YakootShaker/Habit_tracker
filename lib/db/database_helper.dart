import 'package:sqflite/sqflite.dart';

import '../models/habit.dart';

/// SQLite access for habits (Android / iOS).
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _table = 'habits';
  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      '$dir/habits.db',
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            time TEXT NOT NULL DEFAULT '',
            frequency TEXT NOT NULL DEFAULT 'Daily',
            color INTEGER NOT NULL DEFAULT 0,
            last_done_date TEXT
          )
        ''');
      },
    );
  }

  Future<List<Habit>> getHabits() async {
    final db = await database;
    final rows = await db.query(_table, orderBy: 'id ASC');
    return rows.map(Habit.fromMap).toList();
  }

  Future<int> insert(Habit habit) async {
    final db = await database;
    final map = habit.toMap()..remove('id');
    return db.insert(_table, map);
  }

  Future<int> update(Habit habit) async {
    final db = await database;
    return db.update(_table, habit.toMap(), where: 'id = ?', whereArgs: [habit.id]);
  }

  Future<int> delete(int id) async {
    final db = await database;
    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> clearAllDone() async {
    final db = await database;
    return db.update(_table, {'last_done_date': null});
  }
}
