import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:it_lingo/models/term.dart';
import 'package:it_lingo/services/qr_service.dart';

Term _sampleTerm(String id, {String major = 'security'}) => Term(
      id: id,
      term: 'Term $id',
      definition: 'Định nghĩa của $id',
      major: major,
    );

void main() {
  group('encodeTermsForQr', () {
    test('tạo đúng định dạng JSON {"v":1,"ids":[...]}', () {
      final terms = [
        _sampleTerm('sec_phishing'),
        _sampleTerm('net_dns', major: 'network'),
        _sampleTerm('pro_api', major: 'programming'),
      ];

      final payload = encodeTermsForQr(terms);
      final decoded = jsonDecode(payload) as Map<String, Object?>;

      expect(decoded, {
        'v': 1,
        'ids': ['sec_phishing', 'net_dns', 'pro_api'],
      });
    });

    test('loại trùng ID và loại thuật ngữ tự thêm có tiền tố user_', () {
      final terms = [
        _sampleTerm('sec_phishing'),
        _sampleTerm('user_1700000000000'),
        _sampleTerm('sec_phishing'),
        _sampleTerm('net_dns', major: 'network'),
        _sampleTerm('user_1700000000001'),
      ];

      final payload = encodeTermsForQr(terms);
      final decoded = jsonDecode(payload) as Map<String, Object?>;

      expect(decoded['ids'], ['sec_phishing', 'net_dns']);
    });

    test('báo lỗi khi rỗng, chỉ toàn thuật ngữ tự thêm hoặc quá 20 ID', () {
      expect(() => encodeTermsForQr(const []), throwsFormatException);

      expect(
        () => encodeTermsForQr([
          _sampleTerm('user_1700000000000'),
          _sampleTerm('user_1700000000001'),
        ]),
        throwsFormatException,
      );

      final twentyOne = [
        for (var i = 1; i <= 21; i++) _sampleTerm('sec_$i'),
      ];
      expect(() => encodeTermsForQr(twentyOne), throwsFormatException);
    });

    test('chấp nhận đúng 20 ID hệ thống', () {
      final twenty = [
        for (var i = 1; i <= 20; i++) _sampleTerm('sec_$i'),
      ];

      final payload = encodeTermsForQr(twenty);
      expect(decodeQrIds(payload), hasLength(20));
    });
  });

  group('decodeQrIds / resolveTermsFromQr', () {
    final localTerms = [
      _sampleTerm('sec_phishing'),
      _sampleTerm('net_dns', major: 'network'),
      _sampleTerm('pro_api', major: 'programming'),
      _sampleTerm('user_1700000000000'),
    ];

    test('đối chiếu tìm thấy đúng Term, đếm ID thiếu và gộp ID trùng', () {
      final payload = jsonEncode({
        'v': 1,
        'ids': [
          'sec_phishing',
          'missing_one',
          'sec_phishing',
          'net_dns',
          'missing_one',
          'user_1700000000000',
        ],
      });

      final result = resolveTermsFromQr(payload, localTerms);

      expect(
        result.foundTerms.map((t) => t.id),
        ['sec_phishing', 'net_dns'],
      );
      // Gồm 'missing_one' (tính 1 lần) và 'user_1700000000000' (bị loại ghép).
      expect(result.missingCount, 2);
    });

    test('báo lỗi rõ ràng với mọi chuỗi QR sai định dạng', () {
      // Rỗng / không phải JSON.
      expect(() => decodeQrIds('   '), throwsFormatException);
      expect(() => decodeQrIds('không phải json'), throwsFormatException);

      // Gốc không phải Map.
      expect(() => decodeQrIds('[]'), throwsFormatException);

      // Sai phiên bản.
      expect(
        () => decodeQrIds(jsonEncode({'v': 2, 'ids': ['sec_phishing']})),
        throwsFormatException,
      );
      expect(
        () => decodeQrIds(jsonEncode({'v': '1', 'ids': ['sec_phishing']})),
        throwsFormatException,
      );

      // Thiếu ids / ids không phải List / ids rỗng.
      expect(
        () => decodeQrIds(jsonEncode({'v': 1})),
        throwsFormatException,
      );
      expect(
        () => decodeQrIds(jsonEncode({'v': 1, 'ids': 'sec_phishing'})),
        throwsFormatException,
      );
      expect(
        () => decodeQrIds(jsonEncode({'v': 1, 'ids': []})),
        throwsFormatException,
      );

      // Quá 20 ID (kể cả khi có ID trùng).
      final tooMany = jsonEncode({
        'v': 1,
        'ids': [for (var i = 1; i <= 21; i++) 'sec_$i'],
      });
      expect(() => decodeQrIds(tooMany), throwsFormatException);

      final tooManyDuplicates = jsonEncode({
        'v': 1,
        'ids': List.filled(21, 'sec_phishing'),
      });
      expect(() => decodeQrIds(tooManyDuplicates), throwsFormatException);

      // Phần tử ID không hợp lệ.
      expect(
        () => decodeQrIds(jsonEncode({'v': 1, 'ids': ['sec_phishing', 123]})),
        throwsFormatException,
      );
      expect(
        () => decodeQrIds(jsonEncode({'v': 1, 'ids': ['   ']})),
        throwsFormatException,
      );
    });
  });
}
