import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/term.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();
  static const String _tableName = 'terms';
  static const String _seedAssetPath = 'assets/terms.json';

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'it_lingo.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, v) => db.execute('''
        CREATE TABLE $_tableName(
          id TEXT PRIMARY KEY,
          term TEXT NOT NULL,
          definition TEXT NOT NULL,
          major TEXT NOT NULL,
          example TEXT NOT NULL,
          source_url TEXT NOT NULL,
          aliases TEXT NOT NULL,
          related TEXT NOT NULL,
          is_favorite INTEGER NOT NULL,
          wrong_count INTEGER NOT NULL,
          correct_streak INTEGER NOT NULL
        )
      '''),
    );
  }

  Future<void> seedIfEmpty() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM $_tableName'),
        ) ??
        0;
    if (count > 0) return;

    final raw = await rootBundle.loadString(_seedAssetPath);
    final terms = decodeTerms(raw);

    final batch = db.batch();
    for (final t in terms) {
      batch.insert(_tableName, t.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<List<Term>> getAll() async {
    final db = await database;
    final rows = await db.query(
      _tableName,
      orderBy: 'term COLLATE NOCASE ASC',
    );
    return rows.map(Term.fromMap).toList();
  }

  Future<int> insert(Term t) async {
    final db = await database;
    return db.insert(_tableName, t.toMap());
  }

  Future<int> update(Term t) async {
    final db = await database;
    return db.update(
      _tableName,
      t.toMap(),
      where: 'id = ?',
      whereArgs: [t.id],
    );
  }

  Future<int> delete(String id) async {
    final db = await database;
    return db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
