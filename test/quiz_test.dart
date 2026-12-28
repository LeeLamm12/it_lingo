import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:it_lingo/models/term.dart';
import 'package:it_lingo/services/quiz_service.dart';

Term _makeTerm(
  String id,
  String major, {
  String? definition,
  int wrongCount = 0,
  int correctStreak = 0,
}) =>
    Term(
      id: id,
      term: 'Term $id',
      definition: definition ?? 'Định nghĩa của $id',
      major: major,
      wrongCount: wrongCount,
      correctStreak: correctStreak,
    );

void main() {
  group('generateQuiz', () {
    test('mỗi câu có 4 đáp án không trùng và đáp án nhiễu cùng ngành', () {
      final allTerms = [
        for (var i = 1; i <= 5; i++) _makeTerm('sec_$i', 'security'),
        for (var i = 1; i <= 5; i++) _makeTerm('pro_$i', 'programming'),
        for (var i = 1; i <= 5; i++) _makeTerm('net_$i', 'network'),
      ];

      final questions = generateQuiz(
        allTerms,
        preferredMajor: 'security',
        random: Random(42),
      );

      final secDefs = allTerms
          .where((t) => t.major == 'security')
          .map((t) => t.definition)
          .toSet();

      expect(questions, hasLength(5));
      expect(questions.map((q) => q.term.id).toSet(), hasLength(5));

      for (final q in questions) {
        expect(q.term.major, 'security');
        expect(q.options, hasLength(4));
        expect(q.options.toSet(), hasLength(4));
        expect(q.correctDefinition, q.term.definition);
        for (final opt in q.options) {
          expect(secDefs.contains(opt), isTrue);
        }
      }
    });

    test('bù đáp án nhiễu từ ngành khác khi ngành ưu tiên không đủ 4 mục', () {
      final allTerms = [
        _makeTerm('sec_1', 'security'),
        _makeTerm('sec_2', 'security'),
        _makeTerm('pro_1', 'programming'),
        _makeTerm('net_1', 'network'),
        _makeTerm('net_2', 'network'),
      ];

      final questions = generateQuiz(
        allTerms,
        preferredMajor: 'security',
        random: Random(7),
      );

      // Chỉ hỏi trong ngành ưu tiên (2 câu), không lấy thêm câu từ ngành khác.
      expect(questions, hasLength(2));
      for (final q in questions) {
        expect(q.term.major, 'security');
        expect(q.options, hasLength(4));
        expect(q.options.toSet(), hasLength(4));
        expect(q.correctDefinition, q.term.definition);
      }
    });

    test('xáo trộn vị trí đáp án đúng thay vì luôn ở một vị trí', () {
      final allTerms = [
        for (var i = 1; i <= 12; i++) _makeTerm('sec_$i', 'security'),
      ];

      final questions = generateQuiz(
        allTerms,
        preferredMajor: 'security',
        random: Random(123),
      );

      expect(questions, hasLength(10));
      final positions = questions.map((q) => q.correctIndex).toSet();
      expect(positions.length, greaterThan(1));
    });

    test('giới hạn tối đa 10 câu và không lặp câu', () {
      final allTerms = [
        for (var i = 1; i <= 20; i++) _makeTerm('pro_$i', 'programming'),
      ];

      final questions = generateQuiz(
        allTerms,
        preferredMajor: 'programming',
        maxQuestions: 10,
        random: Random(99),
      );

      expect(questions, hasLength(10));
      expect(questions.map((q) => q.term.id).toSet(), hasLength(10));
    });

    test('ưu tiên câu wrongCount > 0 trước và giảm dần theo wrongCount', () {
      final allTerms = [
        _makeTerm('sec_1', 'security', wrongCount: 0),
        _makeTerm('sec_2', 'security', wrongCount: 1),
        _makeTerm('sec_3', 'security', wrongCount: 0),
        _makeTerm('sec_4', 'security', wrongCount: 4),
        _makeTerm('sec_5', 'security', wrongCount: 2),
      ];

      final questions = generateQuiz(
        allTerms,
        preferredMajor: 'security',
        random: Random(5),
      );

      final ids = questions.map((q) => q.term.id).toList();
      expect(ids.sublist(0, 3), ['sec_4', 'sec_5', 'sec_2']);
      expect(ids.sublist(3).toSet(), {'sec_1', 'sec_3'});
    });

    test('trả về danh sách rỗng khi toàn bộ dữ liệu không đủ 4 định nghĩa', () {
      final onlyThree = [
        _makeTerm('sec_1', 'security'),
        _makeTerm('sec_2', 'security'),
        _makeTerm('sec_3', 'security'),
      ];
      expect(
        generateQuiz(onlyThree, preferredMajor: 'security'),
        isEmpty,
      );

      final duplicatedDefs = [
        _makeTerm('sec_1', 'security', definition: 'Trùng nhau'),
        _makeTerm('sec_2', 'security', definition: '  trùng nhau  '),
        _makeTerm('sec_3', 'security', definition: 'Khác 1'),
        _makeTerm('sec_4', 'security', definition: 'Khác 2'),
      ];
      expect(
        generateQuiz(duplicatedDefs, preferredMajor: 'security'),
        isEmpty,
      );
    });

    test('preferredMajor là null vẫn sinh câu hỏi từ toàn bộ thuật ngữ', () {
      final allTerms = [
        _makeTerm('sec_1', 'security'),
        _makeTerm('pro_1', 'programming'),
        _makeTerm('net_1', 'network'),
        _makeTerm('net_2', 'network'),
      ];

      final questions = generateQuiz(
        allTerms,
        preferredMajor: null,
        random: Random(11),
      );

      expect(questions, hasLength(4));
      for (final q in questions) {
        expect(q.options, hasLength(4));
        expect(q.options.toSet(), hasLength(4));
      }
    });

    test('trả về danh sách rỗng khi ngành ưu tiên không có thuật ngữ nào', () {
      final allTerms = [
        for (var i = 1; i <= 5; i++) _makeTerm('net_$i', 'network'),
      ];

      expect(
        generateQuiz(allTerms, preferredMajor: 'security'),
        isEmpty,
      );
      expect(
        generateQuiz(allTerms, preferredMajor: 'ai'),
        isEmpty,
      );
    });
  });

  group('applyQuizAnswer', () {
    test('trả lời đúng tăng correctStreak và giảm wrongCount tối thiểu 0', () {
      const wrongTerm = Term(
        id: 'sec_1',
        term: 'Phishing',
        definition: 'Lừa đảo.',
        major: 'security',
        isFavorite: true,
        wrongCount: 2,
        correctStreak: 0,
      );

      final first = applyQuizAnswer(wrongTerm, isCorrect: true);
      expect(first.correctStreak, 1);
      expect(first.wrongCount, 1);
      expect(first.isFavorite, isTrue);
      expect(first.id, 'sec_1');

      final second = applyQuizAnswer(first, isCorrect: true);
      expect(second.correctStreak, 2);
      expect(second.wrongCount, 0);

      final third = applyQuizAnswer(second, isCorrect: true);
      expect(third.correctStreak, 3);
      expect(third.wrongCount, 0);
    });

    test('trả lời sai đặt lại correctStreak về 0 và tăng wrongCount', () {
      const learnedTerm = Term(
        id: 'pro_1',
        term: 'Recursion',
        definition: 'Đệ quy.',
        major: 'programming',
        related: ['pro_2'],
        wrongCount: 1,
        correctStreak: 3,
      );

      final updated = applyQuizAnswer(learnedTerm, isCorrect: false);
      expect(updated.correctStreak, 0);
      expect(updated.wrongCount, 2);
      expect(updated.related, ['pro_2']);
      expect(updated.id, 'pro_1');
    });
  });
}
