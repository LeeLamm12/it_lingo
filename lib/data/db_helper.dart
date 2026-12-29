import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../config/const.dart';
import '../models/term.dart';

/// Kiểm tra có cần chạy nạp bổ sung dữ liệu mẫu từ `assets/terms.json` hay không.
/// Chỉ chạy khi bảng rỗng hoặc [targetVersion] lớn hơn [savedVersion].
bool shouldSeedTerms({
  required int savedVersion,
  required int targetVersion,
  required int existingRowCount,
}) {
  return existingRowCount == 0 || savedVersion < targetVersion;
}

/// Chỉ thêm ID chưa có trong một giao dịch, giữ nguyên dữ liệu học cũ.
Future<int> insertNewTerms(Database db, List<Term> terms) async =>
    (await insertNewTermIds(db, terms)).length;

Future<List<String>> insertNewTermIds(Database db, List<Term> terms) {
  return db.transaction((txn) async {
    final rows = await txn.query('terms', columns: ['id']);
    final ids = rows.map((row) => row['id'] as String).toSet();
    final inserted = <String>[];
    for (final term in terms) {
      if (!ids.add(term.id)) continue;
      await txn.insert('terms', term.toMap());
      inserted.add(term.id);
    }
    return inserted;
  });
}

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();
  static const String _tableName = 'terms';
  static const String _seedAssetPath = 'assets/terms.json';
  static const String seedVersionKey = 'seed_version';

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

  /// Nạp bổ sung thuật ngữ từ `assets/terms.json` theo `seed_version`.
  /// - Dùng `ConflictAlgorithm.ignore` để giữ nguyên yêu thích, lịch sử học
  ///   và thuật ngữ tự thêm (`user_*`).
  /// - Sau khi commit thành công mới lưu `seed_version`, nên thuật ngữ đã xóa
  ///   sẽ không tự hiện lại ở các lần mở app sau.
  Future<void> seedIfEmpty({int targetVersion = AppConst.seedVersion}) async {
    final db = await database;
    final prefs = await SharedPreferences.getInstance();
    final savedVersion = prefs.getInt(seedVersionKey) ?? 0;
    final count =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM $_tableName'),
        ) ??
        0;

    if (!shouldSeedTerms(
      savedVersion: savedVersion,
      targetVersion: targetVersion,
      existingRowCount: count,
    )) {
      return;
    }

    final raw = await rootBundle.loadString(_seedAssetPath);
    final terms = decodeTerms(raw);

    final batch = db.batch();
    for (final t in terms) {
      batch.insert(
        _tableName,
        t.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
    await prefs.setInt(seedVersionKey, targetVersion);
  }

  Future<List<Term>> getAll() async {
    final db = await database;
    final rows = await db.query(_tableName, orderBy: 'term COLLATE NOCASE ASC');
    return rows.map(Term.fromMap).toList();
  }

  Future<int> insert(Term t) async {
    final db = await database;
    return db.insert(_tableName, t.toMap());
  }

  Future<int> insertDownloadedTerms(List<Term> terms) async {
    return (await insertDownloadedTermIds(terms)).length;
  }

  Future<List<String>> insertDownloadedTermIds(List<Term> terms) async {
    return insertNewTermIds(await database, terms);
  }

  Future<int> update(Term t) async {
    final db = await database;
    return db.update(_tableName, t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  }

  Future<int> delete(String id) async {
    final db = await database;
    return db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }
}
