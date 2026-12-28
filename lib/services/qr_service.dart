import 'dart:convert';

import '../config/const.dart';
import '../models/term.dart';

/// Phiên bản định dạng JSON của mã QR theo guide: `{"v":1,"ids":[...]}`.
const int qrPayloadVersion = 1;

/// Số ID thuật ngữ tối đa trong một mã QR (B7).
const int maxQrTerms = AppConst.maxQrTerms;

/// Tiền tố ID của thuật ngữ người dùng tự thêm (`user_<timestamp>`).
const String userTermIdPrefix = 'user_';

/// Kết quả khi đọc mã QR và đối chiếu với danh sách thuật ngữ trên máy.
class QrDecodeResult {
  final List<Term> foundTerms;
  final int missingCount;

  const QrDecodeResult({
    required this.foundTerms,
    required this.missingCount,
  });
}

/// Kiểm tra ID có phải thuật ngữ tự thêm trên máy hay không.
///
/// Các ID dạng `user_<millisecondsSinceEpoch>` được tạo độc lập trên từng máy
/// nên có thể trùng nhau giữa hai thiết bị và làm quét nhầm sang từ khác.
bool isUserTermId(String id) => id.trim().startsWith(userTermIdPrefix);

/// Tạo chuỗi JSON `{"v":1,"ids":[...]}` từ danh sách [terms] (B7).
///
/// - Tự động loại ID rỗng, ID trùng (giữ thứ tự xuất hiện đầu tiên).
/// - Loại các thuật ngữ tự thêm có tiền tố `user_` để tránh trùng ID giữa
///   hai máy dẫn đến quét nhầm sang thuật ngữ khác.
/// - Ném [FormatException] nếu không còn ID hợp lệ hoặc vượt [maxQrTerms].
String encodeTermsForQr(List<Term> terms) {
  final uniqueIds = <String>[];
  final seen = <String>{};

  for (final term in terms) {
    final id = term.id.trim();
    if (id.isEmpty || isUserTermId(id)) continue;
    if (seen.add(id)) {
      uniqueIds.add(id);
    }
  }

  if (uniqueIds.isEmpty) {
    throw const FormatException(
      'Không có thuật ngữ hệ thống hợp lệ để tạo mã QR '
      '(thuật ngữ tự thêm không được đưa vào QR vì có thể trùng ID giữa hai máy).',
    );
  }

  if (uniqueIds.length > maxQrTerms) {
    throw FormatException(
      'Tối đa $maxQrTerms thuật ngữ mỗi mã QR (hiện có ${uniqueIds.length}).',
    );
  }

  return jsonEncode({
    'v': qrPayloadVersion,
    'ids': uniqueIds,
  });
}

/// Giải mã chuỗi JSON `{"v":1,"ids":[...]}` thành danh sách ID duy nhất.
///
/// - ID trùng chỉ tính một lần (giữ thứ tự đầu tiên).
/// - Ném [FormatException] với thông báo tiếng Việt rõ ràng khi chuỗi rỗng,
///   không phải JSON, sai cấu trúc, sai phiên bản, rỗng danh sách ID,
///   phần tử không phải chuỗi không rỗng, hoặc quá [maxQrTerms] ID.
List<String> decodeQrIds(String source) {
  final trimmed = source.trim();
  if (trimmed.isEmpty) {
    throw const FormatException('Dữ liệu mã QR trống.');
  }

  final Object? decoded;
  try {
    decoded = jsonDecode(trimmed);
  } on FormatException {
    throw const FormatException('Mã QR không phải định dạng JSON hợp lệ.');
  }

  if (decoded is! Map) {
    throw const FormatException('Cấu trúc mã QR phải là một đối tượng JSON.');
  }

  final version = decoded['v'];
  if (version is! int || version != qrPayloadVersion) {
    throw FormatException('Phiên bản mã QR không được hỗ trợ: $version.');
  }

  final rawIds = decoded['ids'];
  if (rawIds is! List) {
    throw const FormatException('Mã QR thiếu trường danh sách "ids".');
  }
  if (rawIds.isEmpty) {
    throw const FormatException('Mã QR không chứa ID thuật ngữ nào.');
  }
  if (rawIds.length > maxQrTerms) {
    throw FormatException(
      'Mã QR chứa quá $maxQrTerms ID thuật ngữ (${rawIds.length}).',
    );
  }

  final uniqueIds = <String>[];
  final seen = <String>{};

  for (var i = 0; i < rawIds.length; i++) {
    final item = rawIds[i];
    if (item is! String || item.trim().isEmpty) {
      throw FormatException(
        'ID thứ ${i + 1} trong mã QR phải là chuỗi không rỗng.',
      );
    }
    final cleanId = item.trim();
    if (seen.add(cleanId)) {
      uniqueIds.add(cleanId);
    }
  }

  return uniqueIds;
}

/// Đọc chuỗi QR và đối chiếu với danh sách [localTerms] hiện có trên máy.
///
/// Trả về các [Term] tìm thấy (theo đúng thứ tự trong QR, không trùng) và
/// số lượng ID không có trên máy ([QrDecodeResult.missingCount]).
/// Các ID tự thêm có tiền tố `user_` cũng không được ghép với dữ liệu máy
/// để tránh trùng ID giữa hai thiết bị.
QrDecodeResult resolveTermsFromQr(String source, List<Term> localTerms) {
  final ids = decodeQrIds(source);
  final termsById = <String, Term>{
    for (final term in localTerms) term.id: term,
  };

  final foundTerms = <Term>[];
  var missingCount = 0;

  for (final id in ids) {
    if (isUserTermId(id)) {
      missingCount++;
      continue;
    }
    final match = termsById[id];
    if (match != null) {
      foundTerms.add(match);
    } else {
      missingCount++;
    }
  }

  return QrDecodeResult(
    foundTerms: foundTerms,
    missingCount: missingCount,
  );
}
