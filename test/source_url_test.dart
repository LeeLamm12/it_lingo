import 'package:flutter_test/flutter_test.dart';
import 'package:it_lingo/services/source_url_service.dart';

void main() {
  group('parseSourceUrl', () {
    test('chấp nhận HTTPS có máy chủ và bỏ khoảng trắng ngoài', () {
      final uri = parseSourceUrl(
        '  https://example.com/docs?q=flutter#intro  ',
      );
      expect(uri?.scheme, 'https');
      expect(uri?.host, 'example.com');
      expect(uri?.fragment, 'intro');
    });

    test('từ chối nguồn rỗng, HTTP, đường dẫn tương đối và scheme khác', () {
      for (final source in [
        '',
        '   ',
        'http://example.com',
        '/docs',
        'example.com',
        'https:docs',
        'https://',
        'javascript:alert(1)',
        'file:///tmp/file',
        'https://exa mple.com',
        'https://[invalid',
      ]) {
        expect(parseSourceUrl(source), isNull, reason: source);
      }
    });
  });
}
