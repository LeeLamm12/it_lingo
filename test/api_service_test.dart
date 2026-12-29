import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite/sqflite.dart';

import 'package:it_lingo/data/db_helper.dart';
import 'package:it_lingo/models/term.dart';
import 'package:it_lingo/services/api_service.dart';

class _MemoryDatabase implements Database, Transaction {
  final rows = <String, Map<String, Object?>>{};

  @override
  Future<T> transaction<T>(
    Future<T> Function(Transaction txn) action, {
    bool? exclusive,
  }) => action(this);

  @override
  Future<List<Map<String, Object?>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async => [
    for (final id in rows.keys) {'id': id},
  ];

  @override
  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    String? nullColumnHack,
    ConflictAlgorithm? conflictAlgorithm,
  }) async {
    final id = values['id'] as String;
    if (rows.containsKey(id)) throw StateError('Trùng ID');
    rows[id] = Map.of(values);
    return rows.length;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('Tệp online hợp lệ và không trùng ID hoặc tên với dữ liệu mẫu', () {
    final old = decodeTerms(File('assets/terms.json').readAsStringSync());
    final online = decodeTerms(
      File('online/terms_online.json').readAsStringSync(),
    );
    expect(online, hasLength(10));
    final ids = old.map((t) => t.id).toSet();
    final names = old.map((t) => t.term.trim().toLowerCase()).toSet();
    for (final term in online) {
      expect(ids.add(term.id), isTrue, reason: term.id);
      expect(
        names.add(term.term.trim().toLowerCase()),
        isTrue,
        reason: term.term,
      );
      expect(Uri.parse(term.sourceUrl).scheme, 'https');
    }
  });

  test('GET đúng URL và giải mã UTF-8', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(
        request.url.toString(),
        'https://raw.githubusercontent.com/LeeLamm12/it_lingo/main/online/terms_online.json',
      );
      return http.Response.bytes(
        utf8.encode(File('online/terms_online.json').readAsStringSync()),
        200,
      );
    });
    final service = ApiService(client: client);
    final terms = await service.fetchTerms();
    expect(terms, hasLength(10));
    expect(terms.first.definition, contains('bất đồng bộ'));
    service.close();
  });

  test('Báo lỗi tiếng Việt cho HTTP, JSON, UTF-8 và mất mạng', () async {
    for (final response in [
      http.Response('missing', 404),
      http.Response('not json', 200),
      http.Response.bytes([0xff], 200),
    ]) {
      final service = ApiService(client: MockClient((_) async => response));
      await expectLater(
        service.fetchTerms(),
        throwsA(isA<ApiServiceException>()),
      );
      service.close();
    }
    final offline = ApiService(
      client: MockClient((_) async {
        throw http.ClientException('offline');
      }),
    );
    await expectLater(
      offline.fetchTerms(),
      throwsA(
        isA<ApiServiceException>().having(
          (e) => e.message,
          'message',
          contains('mạng'),
        ),
      ),
    );
    offline.close();
  });

  testWidgets('Hết 10 giây báo lỗi chờ', (tester) async {
    final pending = Completer<http.Response>();
    final service = ApiService(client: MockClient((_) => pending.future));
    final result = expectLater(
      service.fetchTerms(),
      throwsA(
        isA<ApiServiceException>().having(
          (e) => e.message,
          'message',
          contains('chờ'),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 10));
    await result;
    service.close();
  });

  test('ID đã có không ghi đè yêu thích và lịch sử học', () async {
    final db = _MemoryDatabase();
    const original = Term(
      id: 'a',
      term: 'Cũ',
      definition: 'Cũ',
      major: 'programming',
      isFavorite: true,
      wrongCount: 3,
      correctStreak: 2,
    );
    await db.insert('terms', original.toMap());
    const duplicate = Term(
      id: 'a',
      term: 'Mới',
      definition: 'Mới',
      major: 'programming',
    );
    const fresh = Term(
      id: 'b',
      term: 'Khác',
      definition: 'Khác',
      major: 'programming',
    );
    expect(await insertNewTermIds(db, [duplicate, fresh, fresh]), ['b']);
    expect(db.rows['a'], original.toMap());
    expect(await insertNewTermIds(db, [duplicate, fresh]), isEmpty);
    expect(await insertNewTerms(db, [duplicate, fresh]), 0);
  });
}
