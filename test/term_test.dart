import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:it_lingo/config/const.dart';
import 'package:it_lingo/models/term.dart';
import 'package:it_lingo/providers/settings_provider.dart';
import 'package:it_lingo/screens/settings_screen.dart';
import 'package:it_lingo/screens/term_form_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, Object?> _validJsonItem({
  String id = 'sec_phishing',
  String term = 'Phishing',
  String definition = 'Lừa đảo trực tuyến để đánh cắp thông tin.',
  String major = 'security',
  Object? example = 'Ví dụ email giả mạo.',
  Object? sourceUrl = 'https://attack.mitre.org/techniques/T1566/',
  Object? aliases = const ['lừa đảo'],
  Object? related = const <String>[],
}) =>
    {
      'id': id,
      'term': term,
      'definition': definition,
      'major': major,
      'example': example,
      'source_url': sourceUrl,
      'aliases': aliases,
      'related': related,
    };

void main() {
  group('Term toMap / fromMap / copyWith', () {
    test('chuyển đổi qua lại giữ nguyên toàn bộ thuộc tính', () {
      const original = Term(
        id: 'pro_recursion',
        term: 'Recursion',
        definition: 'Hàm tự gọi lại chính nó.',
        major: 'programming',
        example: 'Tính giai thừa.',
        sourceUrl: 'https://developer.mozilla.org/en-US/docs/Glossary/Recursion',
        aliases: ['đệ quy'],
        related: ['pro_closure'],
        isFavorite: true,
        wrongCount: 2,
        correctStreak: 3,
      );

      final restored = Term.fromMap(original.toMap());

      expect(restored.id, original.id);
      expect(restored.term, original.term);
      expect(restored.definition, original.definition);
      expect(restored.major, original.major);
      expect(restored.example, original.example);
      expect(restored.sourceUrl, original.sourceUrl);
      expect(restored.aliases, original.aliases);
      expect(restored.related, original.related);
      expect(restored.isFavorite, original.isFavorite);
      expect(restored.wrongCount, original.wrongCount);
      expect(restored.correctStreak, original.correctStreak);
    });

    test('copyWith cập nhật được cả sourceUrl, aliases và related', () {
      const original = Term(
        id: 'net_dns',
        term: 'DNS',
        definition: 'Phân giải tên miền.',
        major: 'network',
      );

      final updated = original.copyWith(
        sourceUrl: 'https://datatracker.ietf.org/doc/html/rfc1035',
        aliases: ['Domain Name System'],
        related: ['net_tcp'],
        isFavorite: true,
      );

      expect(updated.id, original.id);
      expect(updated.term, original.term);
      expect(updated.sourceUrl, 'https://datatracker.ietf.org/doc/html/rfc1035');
      expect(updated.aliases, ['Domain Name System']);
      expect(updated.related, ['net_tcp']);
      expect(updated.isFavorite, isTrue);
      // Bản gốc không bị thay đổi.
      expect(original.sourceUrl, '');
      expect(original.aliases, isEmpty);
      expect(original.related, isEmpty);
    });
  });

  group('decodeTerms', () {
    test('đọc dữ liệu hợp lệ thành công', () {
      final source = jsonEncode([_validJsonItem()]);
      final terms = decodeTerms(source);

      expect(terms, hasLength(1));
      expect(terms.first.id, 'sec_phishing');
      expect(terms.first.sourceUrl, 'https://attack.mitre.org/techniques/T1566/');
      expect(terms.first.aliases, ['lừa đảo']);
      expect(terms.first.related, isEmpty);
      expect(terms.first.isFavorite, isFalse);
      expect(terms.first.wrongCount, 0);
      expect(terms.first.correctStreak, 0);
    });

    test('ném FormatException khi chuỗi không phải JSON hợp lệ', () {
      expect(() => decodeTerms('{không hợp lệ'), throwsFormatException);
    });

    test('ném FormatException khi gốc JSON không phải List', () {
      expect(() => decodeTerms(jsonEncode(_validJsonItem())), throwsFormatException);
    });

    test('ném FormatException khi có phần tử không phải Map', () {
      final source = jsonEncode([_validJsonItem(), 'sai kiểu']);
      expect(() => decodeTerms(source), throwsFormatException);
    });

    test('ném FormatException khi thiếu khóa hoặc sai kiểu chuỗi', () {
      final missingKey = _validJsonItem()..remove('example');
      expect(() => decodeTerms(jsonEncode([missingKey])), throwsFormatException);

      final wrongType = _validJsonItem(sourceUrl: 123);
      expect(() => decodeTerms(jsonEncode([wrongType])), throwsFormatException);
    });

    test('ném FormatException khi id rỗng hoặc trùng', () {
      expect(
        () => decodeTerms(jsonEncode([_validJsonItem(id: '   ')])),
        throwsFormatException,
      );

      final dup = jsonEncode([
        _validJsonItem(id: 'sec_phishing'),
        _validJsonItem(id: 'sec_phishing', term: 'Khác'),
      ]);
      expect(() => decodeTerms(dup), throwsFormatException);
    });

    test('ném FormatException khi term hoặc definition rỗng', () {
      expect(
        () => decodeTerms(jsonEncode([_validJsonItem(term: '')])),
        throwsFormatException,
      );
      expect(
        () => decodeTerms(jsonEncode([_validJsonItem(definition: '  ')])),
        throwsFormatException,
      );
    });

    test('ném FormatException khi major không hợp lệ', () {
      expect(
        () => decodeTerms(jsonEncode([_validJsonItem(major: 'unknown_major')])),
        throwsFormatException,
      );
    });

    test('ném FormatException khi aliases hoặc related không phải mảng chuỗi', () {
      expect(
        () => decodeTerms(jsonEncode([_validJsonItem(aliases: 'not a list')])),
        throwsFormatException,
      );
      expect(
        () => decodeTerms(jsonEncode([_validJsonItem(aliases: ['ok', 42])])),
        throwsFormatException,
      );
      expect(
        () => decodeTerms(jsonEncode([_validJsonItem(related: 'net_dns')])),
        throwsFormatException,
      );
      expect(
        () => decodeTerms(jsonEncode([_validJsonItem(related: [null])])),
        throwsFormatException,
      );
    });

    test('không nạp một phần khi mục sau bị sai', () {
      final badSecond = jsonEncode([
        _validJsonItem(id: 'sec_one'),
        _validJsonItem(id: 'sec_two', major: 'invalid'),
      ]);
      expect(() => decodeTerms(badSecond), throwsFormatException);
    });
  });

  group('assets/terms.json', () {
    test('đọc hợp lệ và đạt mọi ràng buộc dữ liệu', () {
      final raw = File('assets/terms.json').readAsStringSync();
      final terms = decodeTerms(raw);

      expect(terms.length, greaterThanOrEqualTo(15));

      final countByMajor = <String, int>{
        for (final major in validMajors) major: 0,
      };
      final allIds = terms.map((t) => t.id).toSet();

      for (final t in terms) {
        countByMajor[t.major] = (countByMajor[t.major] ?? 0) + 1;

        expect(
          t.sourceUrl.isEmpty || t.sourceUrl.startsWith('https://'),
          isTrue,
          reason: '${t.id} có source_url không hợp lệ: ${t.sourceUrl}',
        );

        for (final relatedId in t.related) {
          expect(
            allIds.contains(relatedId),
            isTrue,
            reason: '${t.id} trỏ tới related id không tồn tại: $relatedId',
          );
        }
      }

      for (final major in const [
        AppConst.majorSecurity,
        AppConst.majorProgramming,
        AppConst.majorNetwork,
      ]) {
        expect(
          countByMajor[major],
          greaterThanOrEqualTo(5),
          reason: 'Ngành $major cần ít nhất 5 thuật ngữ',
        );
      }
    });
  });

  group('7 chuyên ngành (AppConst.majorDefs)', () {
    test('đủ 7 ngành, không trùng mã hay tiền tố ID, đủ nhãn và mô tả', () {
      expect(AppConst.majorDefs, hasLength(7));

      final codes = AppConst.majorDefs.map((m) => m.code).toSet();
      final prefixes = AppConst.majorDefs.map((m) => m.idPrefix).toSet();
      expect(codes, hasLength(7));
      expect(prefixes, hasLength(7));
      expect(validMajors, codes);

      expect(
        codes,
        containsAll([
          'security',
          'programming',
          'network',
          'ai',
          'iot',
          'database',
          'cloud',
        ]),
      );

      for (final info in AppConst.majorDefs) {
        expect(info.label.trim(), isNotEmpty);
        expect(info.shortLabel.trim(), isNotEmpty);
        expect(info.description.trim(), isNotEmpty);
        expect(info.idPrefix.endsWith('_'), isTrue);
      }
    });

    test('decodeTerms chấp nhận toàn bộ 7 ngành hợp lệ', () {
      final items = [
        for (final info in AppConst.majorDefs)
          _validJsonItem(
            id: '${info.idPrefix}sample',
            term: 'Term ${info.code}',
            major: info.code,
          ),
      ];

      final decoded = decodeTerms(jsonEncode(items));
      expect(decoded, hasLength(7));
      expect(decoded.map((t) => t.major).toSet(), validMajors);
    });
  });

  group('Ngành không hợp lệ quay về mặc định an toàn', () {
    testWidgets('SettingsScreen không lỗi khi selected_major cũ không hợp lệ',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'selected_major': 'deprecated_major',
      });
      final settings = SettingsProvider();
      await settings.load();

      expect(settings.selectedMajor, isNull);
      expect(settings.hasSelectedMajor, isFalse);

      await tester.pumpWidget(
        ChangeNotifierProvider<SettingsProvider>.value(
          value: settings,
          child: const MaterialApp(home: SettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Chuyên ngành ưu tiên'), findsOneWidget);
    });

    testWidgets('TermFormScreen không lỗi khi sửa Term có major không hợp lệ',
        (tester) async {
      const legacyTerm = Term(
        id: 'legacy_1',
        term: 'Legacy Term',
        definition: 'Thuật ngữ có ngành cũ không còn trong danh sách.',
        major: 'deprecated_major',
      );

      await tester.pumpWidget(
        const MaterialApp(home: TermFormScreen(term: legacyTerm)),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Sửa thuật ngữ'), findsOneWidget);
    });
  });

  group('buildTermFromForm / parseAliasesInput', () {
    test('parseAliasesInput trim khoảng trắng và bỏ phần tử rỗng', () {
      expect(
        parseAliasesInput('  XSS , , script injection,  ,Cross-site  '),
        ['XSS', 'script injection', 'Cross-site'],
      );
      expect(parseAliasesInput(' ,  , '), isEmpty);
    });

    test('tạo mới sinh id user_<timestamp> và trim dữ liệu', () {
      final created = buildTermFromForm(
        term: '  VPN  ',
        definition: '  Mạng riêng ảo.  ',
        major: 'network',
        example: '  Kết nối công ty từ xa.  ',
        sourceUrl: '  https://csrc.nist.gov/glossary  ',
        aliasesText: ' mạng riêng ảo , , Virtual Private Network ',
        timestampMs: 1700000000000,
      );

      expect(created.id, 'user_1700000000000');
      expect(created.term, 'VPN');
      expect(created.definition, 'Mạng riêng ảo.');
      expect(created.major, 'network');
      expect(created.example, 'Kết nối công ty từ xa.');
      expect(created.sourceUrl, 'https://csrc.nist.gov/glossary');
      expect(created.aliases, ['mạng riêng ảo', 'Virtual Private Network']);
      expect(created.related, isEmpty);
      expect(created.isFavorite, isFalse);
      expect(created.wrongCount, 0);
      expect(created.correctStreak, 0);
    });

    test('sửa giữ nguyên id, related, isFavorite, wrongCount, correctStreak', () {
      const existing = Term(
        id: 'sec_xss',
        term: 'XSS',
        definition: 'Định nghĩa cũ.',
        major: 'security',
        related: ['sec_sql_injection'],
        isFavorite: true,
        wrongCount: 3,
        correctStreak: 2,
      );

      final updated = buildTermFromForm(
        existing: existing,
        term: 'Cross-Site Scripting',
        definition: 'Định nghĩa mới.',
        major: 'security',
        aliasesText: 'XSS, ',
      );

      expect(updated.id, 'sec_xss');
      expect(updated.term, 'Cross-Site Scripting');
      expect(updated.definition, 'Định nghĩa mới.');
      expect(updated.aliases, ['XSS']);
      expect(updated.related, ['sec_sql_injection']);
      expect(updated.isFavorite, isTrue);
      expect(updated.wrongCount, 3);
      expect(updated.correctStreak, 2);
    });
  });
}
