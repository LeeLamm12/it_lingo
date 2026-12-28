import '../models/term.dart';

/// Chọn các thuật ngữ liên quan theo thứ tự ID đã lưu.
List<Term> selectRelatedTerms(Term center, List<Term> allTerms) {
  final byId = {for (final term in allTerms) term.id: term};
  final seen = <String>{center.id};
  final result = <Term>[];
  for (final id in center.related) {
    final term = byId[id];
    if (term != null && seen.add(id)) {
      result.add(term);
      if (result.length == 6) break;
    }
  }
  return result;
}
