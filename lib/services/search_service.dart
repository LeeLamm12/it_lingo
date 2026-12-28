import '../models/term.dart';

/// Bảng ánh xạ ký tự tiếng Việt có dấu (gồm cả đ/Đ) sang ký tự ASCII không dấu.
const Map<String, String> _vietnameseMap = {
  'à': 'a', 'á': 'a', 'ả': 'a', 'ã': 'a', 'ạ': 'a',
  'ă': 'a', 'ằ': 'a', 'ắ': 'a', 'ẳ': 'a', 'ẵ': 'a', 'ặ': 'a',
  'â': 'a', 'ầ': 'a', 'ấ': 'a', 'ẩ': 'a', 'ẫ': 'a', 'ậ': 'a',
  'À': 'A', 'Á': 'A', 'Ả': 'A', 'Ã': 'A', 'Ạ': 'A',
  'Ă': 'A', 'Ằ': 'A', 'Ắ': 'A', 'Ẳ': 'A', 'Ẵ': 'A', 'Ặ': 'A',
  'Â': 'A', 'Ầ': 'A', 'Ấ': 'A', 'Ẩ': 'A', 'Ẫ': 'A', 'Ậ': 'A',
  'đ': 'd', 'Đ': 'D',
  'è': 'e', 'é': 'e', 'ẻ': 'e', 'ẽ': 'e', 'ẹ': 'e',
  'ê': 'e', 'ề': 'e', 'ế': 'e', 'ể': 'e', 'ễ': 'e', 'ệ': 'e',
  'È': 'E', 'É': 'E', 'Ẻ': 'E', 'Ẽ': 'E', 'Ẹ': 'E',
  'Ê': 'E', 'Ề': 'E', 'Ế': 'E', 'Ể': 'E', 'Ễ': 'E', 'Ệ': 'E',
  'ì': 'i', 'í': 'i', 'ỉ': 'i', 'ĩ': 'i', 'ị': 'i',
  'Ì': 'I', 'Í': 'I', 'Ỉ': 'I', 'Ĩ': 'I', 'Ị': 'I',
  'ò': 'o', 'ó': 'o', 'ỏ': 'o', 'õ': 'o', 'ọ': 'o',
  'ô': 'o', 'ồ': 'o', 'ố': 'o', 'ổ': 'o', 'ỗ': 'o', 'ộ': 'o',
  'ơ': 'o', 'ờ': 'o', 'ớ': 'o', 'ở': 'o', 'ỡ': 'o', 'ợ': 'o',
  'Ò': 'O', 'Ó': 'O', 'Ỏ': 'O', 'Õ': 'O', 'Ọ': 'O',
  'Ô': 'O', 'Ồ': 'O', 'Ố': 'O', 'Ổ': 'O', 'Ỗ': 'O', 'Ộ': 'O',
  'Ơ': 'O', 'Ờ': 'O', 'Ớ': 'O', 'Ở': 'O', 'Ỡ': 'O', 'Ợ': 'O',
  'ù': 'u', 'ú': 'u', 'ủ': 'u', 'ũ': 'u', 'ụ': 'u',
  'ư': 'u', 'ừ': 'u', 'ứ': 'u', 'ử': 'u', 'ữ': 'u', 'ự': 'u',
  'Ù': 'U', 'Ú': 'U', 'Ủ': 'U', 'Ũ': 'U', 'Ụ': 'U',
  'Ư': 'U', 'Ừ': 'U', 'Ứ': 'U', 'Ử': 'U', 'Ữ': 'U', 'Ự': 'U',
  'ỳ': 'y', 'ý': 'y', 'ỷ': 'y', 'ỹ': 'y', 'ỵ': 'y',
  'Ỳ': 'Y', 'Ý': 'Y', 'Ỷ': 'Y', 'Ỹ': 'Y', 'Ỵ': 'Y',
};

// Dấu tổ hợp Unicode (NFD) đề phòng chuỗi nhập từ bộ gõ tạo dấu rời.
final RegExp _combiningMarks = RegExp(r'[\u0300-\u036f]');

/// Bỏ dấu tiếng Việt (kể cả đ/Đ), giữ nguyên chữ hoa/thường.
String removeDiacritics(String input) {
  final stripped = input.replaceAll(_combiningMarks, '');
  final buffer = StringBuffer();
  for (final rune in stripped.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_vietnameseMap[char] ?? char);
  }
  return buffer.toString();
}

/// Chuẩn hóa chuỗi để so khớp tìm kiếm: bỏ dấu, chuyển chữ thường, cắt khoảng trắng.
String normalizeForSearch(String input) {
  return removeDiacritics(input).toLowerCase().trim();
}

/// Lọc danh sách thuật ngữ theo từ khóa (bỏ dấu, không phân biệt hoa thường)
/// trên 3 trường: `term`, `aliases`, và `definition`.
List<Term> filterTermsByQuery(List<Term> terms, String query) {
  final normalizedQuery = normalizeForSearch(query);
  if (normalizedQuery.isEmpty) {
    return List<Term>.from(terms);
  }

  return terms.where((t) {
    if (normalizeForSearch(t.term).contains(normalizedQuery)) {
      return true;
    }
    if (t.aliases.any((a) => normalizeForSearch(a).contains(normalizedQuery))) {
      return true;
    }
    return normalizeForSearch(t.definition).contains(normalizedQuery);
  }).toList();
}
