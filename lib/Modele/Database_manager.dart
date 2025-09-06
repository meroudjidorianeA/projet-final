import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

class DBHelper {
  DBHelper._();
  static final DBHelper instance = DBHelper._();

  static const _dbName = 'todo.db';
  static const _dbVersion = 1;
  static const tableNotes = 'notes';

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableNotes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            content TEXT NOT NULL,
            createdAt INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  Future<List<Map<String, dynamic>>> fetchNotes() async {
    final db = await database;
    return db.query(tableNotes, orderBy: 'id DESC');
  }

  Future<int> insertNote(String content) async {
    final db = await database;
    return db.insert(tableNotes, {
      'content': content,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<int> updateNote(int id, String content) async {
    final db = await database;
    return db.update(
      tableNotes,
      {'content': content},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    return db.delete(tableNotes, where: 'id = ?', whereArgs: [id]);
  }
}
