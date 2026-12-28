import '../models/term.dart';

/// Một đoạn kết quả sau khi phân tích tô sáng văn bản (B5).
///
/// - Nếu [term] khác `null`: đoạn văn bản [text] khớp với thuật ngữ [term].
/// - Nếu [term] là `null`: đoạn văn bản thường.
class HighlightSegment {
  final String text;
  final Term? term;

  const HighlightSegment({
    required this.text,
    this.term,
  });

  const HighlightSegment.plain(this.text) : term = null;

  bool get isMatch => term != null;
}

class _CandidatePhrase {
  final String phrase;
  final Term term;
  final bool isPrimaryTerm;

  const _CandidatePhrase({
    required this.phrase,
    required this.term,
    required this.isPrimaryTerm,
  });
}

class _MatchRange {
  final int start;
  final int end;
  final Term term;

  const _MatchRange({
    required this.start,
    required this.end,
    required this.term,
  });
}

// Khớp mọi chữ cái (kể cả tiếng Việt có dấu) và chữ số theo chuẩn Unicode.
final RegExp _unicodeWordChar = RegExp(r'[\p{L}\p{N}]', unicode: true);

bool _hasWordCharAt(String text, int index) {
  return _unicodeWordChar.hasMatch(text[index]);
}

bool _overlapsExisting(List<_MatchRange> ranges, int start, int end) {
  for (final r in ranges) {
    if (start < r.end && end > r.start) {
      return true;
    }
  }
  return false;
}

/// Phân tích [text] và đánh dấu các vị trí khớp với `term` hoặc `aliases`
/// trong danh sách [terms].
///
/// Bảo đảm:
/// - Ghép tất cả `segment.text` lại y nguyên [text] ban đầu.
/// - Không phân biệt hoa thường.
/// - Cụm dài khớp trước, không chồng lấn.
/// - Không khớp giữa chữ cái/chữ số (hỗ trợ đầy đủ chữ tiếng Việt có dấu).
/// - Ký tự đặc biệt trong thuật ngữ (`C++`, `.NET`, ...) được thoát an toàn.
List<HighlightSegment> highlightTerms(String text, List<Term> terms) {
  if (text.isEmpty) {
    return const [];
  }
  if (terms.isEmpty) {
    return [HighlightSegment.plain(text)];
  }

  final candidates = <_CandidatePhrase>[];
  for (final t in terms) {
    final mainPhrase = t.term.trim();
    if (mainPhrase.isNotEmpty) {
      candidates.add(
        _CandidatePhrase(phrase: mainPhrase, term: t, isPrimaryTerm: true),
      );
    }
    for (final alias in t.aliases) {
      final cleanAlias = alias.trim();
      if (cleanAlias.isNotEmpty) {
        candidates.add(
          _CandidatePhrase(phrase: cleanAlias, term: t, isPrimaryTerm: false),
        );
      }
    }
  }

  if (candidates.isEmpty) {
    return [HighlightSegment.plain(text)];
  }

  // Cụm dài ưu tiên trước; nếu bằng độ dài thì ưu tiên tên chính hơn alias.
  candidates.sort((a, b) {
    final lenDiff = b.phrase.length.compareTo(a.phrase.length);
    if (lenDiff != 0) return lenDiff;
    if (a.isPrimaryTerm != b.isPrimaryTerm) {
      return a.isPrimaryTerm ? -1 : 1;
    }
    return 0;
  });

  // Loại cụm trùng nhau (không phân biệt hoa thường) sau khi đã sắp xếp ưu tiên.
  final uniqueCandidates = <_CandidatePhrase>[];
  final seenPhrases = <String>{};
  for (final c in candidates) {
    if (seenPhrases.add(c.phrase.toLowerCase())) {
      uniqueCandidates.add(c);
    }
  }

  final matches = <_MatchRange>[];
  for (final candidate in uniqueCandidates) {
    final regex = RegExp(
      RegExp.escape(candidate.phrase),
      caseSensitive: false,
      unicode: true,
    );

    for (final m in regex.allMatches(text)) {
      final start = m.start;
      final end = m.end;
      if (start == end) continue;

      // Ký tự ngay trước và ngay sau không được là chữ cái hoặc chữ số.
      if (start > 0 && _hasWordCharAt(text, start - 1)) continue;
      if (end < text.length && _hasWordCharAt(text, end)) continue;

      if (_overlapsExisting(matches, start, end)) continue;

      matches.add(_MatchRange(start: start, end: end, term: candidate.term));
    }
  }

  if (matches.isEmpty) {
    return [HighlightSegment.plain(text)];
  }

  matches.sort((a, b) => a.start.compareTo(b.start));

  final segments = <HighlightSegment>[];
  var cursor = 0;
  for (final m in matches) {
    if (m.start > cursor) {
      segments.add(HighlightSegment.plain(text.substring(cursor, m.start)));
    }
    segments.add(
      HighlightSegment(
        text: text.substring(m.start, m.end),
        term: m.term,
      ),
    );
    cursor = m.end;
  }

  if (cursor < text.length) {
    segments.add(HighlightSegment.plain(text.substring(cursor)));
  }

  return segments;
}
