import 'package:flutter_test/flutter_test.dart';
import 'package:it_lingo/models/term.dart';
import 'package:it_lingo/services/highlight_service.dart';

Term _term(
  String id,
  String name, {
  String major = 'programming',
  List<String> aliases = const [],
}) =>
    Term(
      id: id,
      term: name,
      definition: 'Định nghĩa của $name',
      major: major,
      aliases: aliases,
    );

void main() {
  group('highlightTerms', () {
    test('ghép lại toàn bộ đoạn văn phải y nguyên bản gốc', () {
      final terms = [
        _term('net_dns', 'DNS', major: 'network'),
        _term('net_http', 'HTTP', major: 'network'),
        _term('sec_phishing', 'Phishing', major: 'security', aliases: ['lừa đảo']),
      ];
      const text = '  Lỗi dns khi truy cập http://example.com do lừa đảo (Phishing)!  ';

      final segments = highlightTerms(text, terms);

      expect(segments.map((s) => s.text).join(), text);
      final matched = segments.where((s) => s.isMatch).toList();
      expect(matched.map((s) => s.text), ['dns', 'http', 'lừa đảo', 'Phishing']);
      expect(matched.map((s) => s.term?.id), [
        'net_dns',
        'net_http',
        'sec_phishing',
        'sec_phishing',
      ]);
    });

    test('ưu tiên cụm dài hơn và không chồng nhau', () {
      final terms = [
        _term('pro_api', 'API'),
        _term('pro_rest_api', 'RESTful API'),
        _term('sec_sql', 'SQL', major: 'security'),
        _term('sec_sqli', 'SQL Injection', major: 'security'),
      ];
      const text = 'Dùng RESTful API tránh SQL Injection, không gọi API thô.';

      final segments = highlightTerms(text, terms);
      final matched = segments.where((s) => s.isMatch).toList();

      expect(segments.map((s) => s.text).join(), text);
      expect(matched.map((s) => s.term?.id), [
        'pro_rest_api',
        'sec_sqli',
        'pro_api',
      ]);
      expect(matched.map((s) => s.text), ['RESTful API', 'SQL Injection', 'API']);
    });

    test('không khớp giữa chữ, kể cả chữ tiếng Việt có dấu', () {
      final terms = [
        _term('pro_api', 'API'),
        _term('sec_xss', 'XSS', major: 'security'),
        _term('vn_ma', 'mã', major: 'security'),
        _term('vn_ma_hoa', 'mã hóa', major: 'security'),
      ];
      const text = 'mAPI, API2, đAPI, XSSă, ăXSS, mãnh liệt, và mã hóa.';

      final segments = highlightTerms(text, terms);
      final matched = segments.where((s) => s.isMatch).toList();

      expect(segments.map((s) => s.text).join(), text);
      expect(matched.map((s) => s.text), ['mã hóa']);
      expect(matched.first.term?.id, 'vn_ma_hoa');
    });

    test('không phân biệt hoa thường với cả thuật ngữ tiếng Việt có dấu', () {
      final terms = [
        _term('vn_de_quy', 'đệ quy', aliases: ['Đệ Quy']),
      ];
      const text = 'Áp dụng ĐỆ QUY trong bài toán.';

      final segments = highlightTerms(text, terms);
      final matched = segments.where((s) => s.isMatch).toList();

      expect(segments.map((s) => s.text).join(), text);
      expect(matched.map((s) => s.text), ['ĐỆ QUY']);
      expect(matched.first.term?.id, 'vn_de_quy');
    });

    test('xử lý an toàn ký tự đặc biệt regex như C++ và .NET', () {
      final terms = [
        _term('pro_cpp', 'C++'),
        _term('pro_dotnet', '.NET'),
        _term('pro_csharp', 'C#'),
      ];
      const text = 'Học C++, .NET và C#; không khớp C++20 hay ASP.NET.';

      final segments = highlightTerms(text, terms);
      final matched = segments.where((s) => s.isMatch).toList();

      expect(segments.map((s) => s.text).join(), text);
      expect(matched.map((s) => s.text), ['C++', '.NET', 'C#']);
      expect(matched.map((s) => s.term?.id), [
        'pro_cpp',
        'pro_dotnet',
        'pro_csharp',
      ]);
    });

    test('cụm trùng giữa tên chính và alias ưu tiên tên chính', () {
      final terms = [
        _term('a', 'Alpha', aliases: ['shared']),
        _term('b', 'shared'),
      ];
      const text = 'Từ khóa shared xuất hiện.';

      final matched = highlightTerms(text, terms).where((s) => s.isMatch).toList();
      expect(matched, hasLength(1));
      expect(matched.first.term?.id, 'b');
    });

    test('xử lý văn bản rỗng, danh sách rỗng và không có kết quả khớp', () {
      expect(highlightTerms('', [_term('net_dns', 'DNS')]), isEmpty);

      final noTerms = highlightTerms('Xin chào DNS', const []);
      expect(noTerms, hasLength(1));
      expect(noTerms.first.isMatch, isFalse);
      expect(noTerms.first.text, 'Xin chào DNS');

      final noMatch = highlightTerms('Không có từ khóa', [_term('net_dns', 'DNS')]);
      expect(noMatch, hasLength(1));
      expect(noMatch.first.isMatch, isFalse);
      expect(noMatch.first.text, 'Không có từ khóa');
    });
  });
}
