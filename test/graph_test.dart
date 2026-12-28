import 'package:flutter_test/flutter_test.dart';
import 'package:it_lingo/models/term.dart';
import 'package:it_lingo/services/graph_service.dart';

Term _term(String id, {List<String> related = const []}) => Term(
  id: id,
  term: id,
  definition: 'Định nghĩa $id',
  major: 'programming',
  related: related,
);

void main() {
  group('selectRelatedTerms', () {
    test('bỏ ID thiếu, trùng và chính nó, giữ thứ tự', () {
      final center = _term('a', related: ['a', 'missing', 'c', 'c', 'b']);
      final terms = [center, _term('b'), _term('c')];
      expect(selectRelatedTerms(center, terms).map((t) => t.id), ['c', 'b']);
    });

    test('chỉ lấy tối đa 6 mục hợp lệ', () {
      final others = [for (var i = 0; i < 9; i++) _term('p$i')];
      final center = _term(
        'center',
        related: ['missing', ...others.map((t) => t.id)],
      );
      expect(selectRelatedTerms(center, others).map((t) => t.id), [
        'p0',
        'p1',
        'p2',
        'p3',
        'p4',
        'p5',
      ]);
    });

    test('danh sách liên quan rỗng', () {
      expect(selectRelatedTerms(_term('a'), []), isEmpty);
    });
  });
}
