import 'package:flutter_test/flutter_test.dart';
import 'package:it_lingo/models/term.dart';
import 'package:it_lingo/services/search_service.dart';

void main() {
  group('removeDiacritics', () {
    test('bỏ dấu toàn bộ nguyên âm tiếng Việt chữ thường', () {
      expect(
        removeDiacritics('àáảãạ ăằắẳẵặ âầấẩẫậ'),
        'aaaaa aaaaaa aaaaaa',
      );
      expect(
        removeDiacritics('èéẻẽẹ êềếểễệ ìíỉĩị'),
        'eeeee eeeeee iiiii',
      );
      expect(
        removeDiacritics('òóỏõọ ôồốổỗộ ơờớởỡợ'),
        'ooooo oooooo oooooo',
      );
      expect(
        removeDiacritics('ùúủũụ ưừứửữự ỳýỷỹỵ'),
        'uuuuu uuuuuu yyyyy',
      );
    });

    test('bỏ dấu cả chữ đ/Đ và giữ nguyên chữ hoa', () {
      expect(removeDiacritics('Đệ quy'), 'De quy');
      expect(removeDiacritics('đường dẫn mạng'), 'duong dan mang');
      expect(removeDiacritics('LỪA ĐẢO TRỰC TUYẾN'), 'LUA DAO TRUC TUYEN');
    });

    test('giữ nguyên chuỗi không dấu và chuỗi rỗng', () {
      expect(removeDiacritics('SQL Injection 101'), 'SQL Injection 101');
      expect(removeDiacritics(''), '');
    });

    test('xử lý dấu tổ hợp Unicode (NFD)', () {
      // 'e' + U+0302 (^) + U+0301 (') + ' ' + 'đ'
      expect(removeDiacritics('e\u0302\u0301 đ'), 'e d');
    });
  });

  group('filterTermsByQuery', () {
    const sampleTerms = [
      Term(
        id: 'sec_phishing',
        term: 'Phishing',
        definition: 'Hình thức lừa đảo qua email để đánh cắp mật khẩu.',
        major: 'security',
        aliases: ['tấn công giả mạo'],
      ),
      Term(
        id: 'pro_recursion',
        term: 'Recursion',
        definition: 'Kỹ thuật một hàm tự gọi lại chính nó.',
        major: 'programming',
        aliases: ['đệ quy'],
      ),
      Term(
        id: 'net_dns',
        term: 'DNS',
        definition: 'Hệ thống phân giải tên miền thành địa chỉ IP.',
        major: 'network',
        aliases: ['Domain Name System'],
      ),
    ];

    test('tìm không dấu khớp với dữ liệu có dấu và đ', () {
      final result = filterTermsByQuery(sampleTerms, 'de quy');
      expect(result.map((t) => t.id), ['pro_recursion']);

      final result2 = filterTermsByQuery(sampleTerms, 'dia chi ip');
      expect(result2.map((t) => t.id), ['net_dns']);
    });

    test('tìm có dấu khớp với từ khóa không phân biệt hoa thường', () {
      final result = filterTermsByQuery(sampleTerms, 'ĐÁNH CẮP');
      expect(result.map((t) => t.id), ['sec_phishing']);
    });

    test('tìm được trong cả term, aliases và definition', () {
      expect(
        filterTermsByQuery(sampleTerms, 'phish').map((t) => t.id),
        ['sec_phishing'],
      );
      expect(
        filterTermsByQuery(sampleTerms, 'domain name').map((t) => t.id),
        ['net_dns'],
      );
      expect(
        filterTermsByQuery(sampleTerms, 'tu goi lai').map((t) => t.id),
        ['pro_recursion'],
      );
    });

    test('từ khóa rỗng trả về bản sao đủ danh sách', () {
      final result = filterTermsByQuery(sampleTerms, '   ');
      expect(result.length, sampleTerms.length);
    });

    test('không khớp trả về danh sách rỗng', () {
      expect(filterTermsByQuery(sampleTerms, 'khong ton tai'), isEmpty);
    });
  });
}
