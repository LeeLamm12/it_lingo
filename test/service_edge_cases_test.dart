import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:it_lingo/models/term.dart';
import 'package:it_lingo/services/highlight_service.dart';
import 'package:it_lingo/services/quiz_service.dart';
import 'package:it_lingo/services/streak_service.dart';

void main() {
  test('decodeTerms chấp nhận nguồn rỗng và giữ ID liên quan', () {
    final terms = decodeTerms(
      jsonEncode([
        {
          'id': 'pro_a',
          'term': 'A',
          'definition': 'Mô tả A',
          'major': 'programming',
          'example': '',
          'source_url': '',
          'aliases': <String>[],
          'related': ['pro_b'],
        },
      ]),
    );
    expect(terms.single.sourceUrl, isEmpty);
    expect(terms.single.related, ['pro_b']);
  });

  test('quiz bỏ định nghĩa nhiễu trùng sau khi chuẩn hóa', () {
    final terms = [
      for (final entry in ['Một', ' một ', 'Hai', 'Ba', 'Bốn'].asMap().entries)
        Term(
          id: 'pro_${entry.key}',
          term: 'Từ ${entry.key}',
          definition: entry.value,
          major: 'programming',
        ),
    ];
    final questions = generateQuiz(terms, random: Random(1));
    expect(questions, isNotEmpty);
    for (final question in questions) {
      expect(
        question.options.map((s) => s.trim().toLowerCase()).toSet(),
        hasLength(4),
      );
    }
  });

  test('tô sáng hai từ cạnh dấu câu', () {
    const term = Term(
      id: 'pro_api',
      term: 'API',
      definition: 'Giao diện ứng dụng',
      major: 'programming',
    );
    final segments = highlightTerms('API,API.', [term]);
    expect(segments.map((s) => s.text).join(), 'API,API.');
    expect(segments.where((s) => s.isMatch), hasLength(2));
  });

  test('streak tiếp tục qua năm mới', () {
    var state = const StreakState();
    for (var i = 0; i < 10; i++) {
      state = applyStudyAnswer(state, DateTime(2026, 12, 31, 23));
    }
    for (var i = 0; i < 10; i++) {
      state = applyStudyAnswer(state, DateTime(2027, 1, 1));
    }
    expect(state.streak, 2);
    expect(state.dailyCounts['2026-12-31'], 10);
    expect(state.dailyCounts['2027-01-01'], 10);
  });
}
