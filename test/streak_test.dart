import 'package:flutter_test/flutter_test.dart';
import 'package:it_lingo/models/term.dart';
import 'package:it_lingo/services/streak_service.dart';

StreakState _answerNTimes(StreakState initial, DateTime now, int times) {
  var state = initial;
  for (var i = 0; i < times; i++) {
    state = applyStudyAnswer(state, now);
  }
  return state;
}

void main() {
  group('streak_service', () {
    test('chưa có dữ liệu trả về streak 0, todayCount 0 và 7 ngày toàn 0', () {
      final now = DateTime(2027, 1, 5, 10, 30);
      final normalized = normalizeStreakState(const StreakState(), now);
      final bars = getLast7Days(normalized, now);

      expect(normalized.streak, 0);
      expect(normalized.todayCount, 0);
      expect(bars.length, 7);
      expect(bars.every((b) => b.count == 0), isTrue);
      expect(bars.last.isToday, isTrue);
      expect(bars.last.dateKey, '2027-01-05');
    });

    test('học 9 câu chưa tăng streak, câu 10 tăng streak = 1, câu 11 giữ 1', () {
      final day1 = DateTime(2027, 1, 1, 9, 0);

      var state = _answerNTimes(const StreakState(), day1, 9);
      expect(state.todayCount, 9);
      expect(state.streak, 0);
      expect(state.lastGoalDate, isNull);

      state = applyStudyAnswer(state, day1);
      expect(state.todayCount, 10);
      expect(state.streak, 1);
      expect(state.lastGoalDate, '2027-01-01');

      state = applyStudyAnswer(state, day1);
      expect(state.todayCount, 11);
      expect(state.streak, 1);
      expect(state.dailyCounts['2027-01-01'], 11);
    });

    test('qua ngày mới đếm lại todayCount = 0 nhưng giữ streak nếu mới qua 1 ngày', () {
      final day1 = DateTime(2027, 1, 1, 23, 55);
      final day2 = DateTime(2027, 1, 2, 0, 5); // chỉ cách 10 phút nhưng khác ngày

      final afterDay1 = _answerNTimes(const StreakState(), day1, 10);
      expect(afterDay1.streak, 1);

      final openDay2 = normalizeStreakState(afterDay1, day2);
      expect(openDay2.todayCount, 0);
      expect(openDay2.streak, 1);
    });

    test('qua ngày mới rồi trả lời câu đầu tiên thì todayCount = 1', () {
      final day1 = DateTime(2027, 1, 1, 20, 0);
      final day2 = DateTime(2027, 1, 2, 8, 0);

      final afterDay1 = _answerNTimes(const StreakState(), day1, 10);
      final firstOnDay2 = applyStudyAnswer(afterDay1, day2);

      expect(firstOnDay2.todayCount, 1);
      expect(firstOnDay2.lastStudyDate, '2027-01-02');
      expect(firstOnDay2.dailyCounts['2027-01-01'], 10);
      expect(firstOnDay2.dailyCounts['2027-01-02'], 1);
      expect(firstOnDay2.streak, 1);
    });

    test('học đủ 10 câu 2 ngày liên tiếp thì streak = 2', () {
      final day1 = DateTime(2027, 1, 1, 18, 0);
      final day2 = DateTime(2027, 1, 2, 18, 0);

      var state = _answerNTimes(const StreakState(), day1, 10);
      state = _answerNTimes(state, day2, 10);

      expect(state.streak, 2);
      expect(state.lastGoalDate, '2027-01-02');
    });

    test('bỏ một ngày rồi mở app thì streak về 0', () {
      final day1 = DateTime(2027, 1, 1, 18, 0);
      final day3 = DateTime(2027, 1, 3, 8, 0); // bỏ trọn ngày 02/01

      final afterDay1 = _answerNTimes(const StreakState(), day1, 10);
      expect(afterDay1.streak, 1);

      final openDay3 = normalizeStreakState(afterDay1, day3);
      expect(openDay3.streak, 0);
      expect(openDay3.todayCount, 0);
    });

    test('đạt mục tiêu sau khi bỏ một ngày thì streak = 1', () {
      final day1 = DateTime(2027, 1, 1, 18, 0);
      final day2 = DateTime(2027, 1, 2, 18, 0);
      final day4 = DateTime(2027, 1, 4, 18, 0); // bỏ trọn ngày 03/01

      var state = _answerNTimes(const StreakState(), day1, 10);
      state = _answerNTimes(state, day2, 10);
      expect(state.streak, 2);

      state = _answerNTimes(state, day4, 10);
      expect(state.streak, 1);
      expect(state.todayCount, 10);
      expect(state.lastGoalDate, '2027-01-04');
    });

    test('dailyCounts chỉ giữ tối đa 7 ngày gần nhất', () {
      var state = const StreakState();
      for (var d = 1; d <= 9; d++) {
        state = applyStudyAnswer(state, DateTime(2027, 1, d, 12, 0));
      }

      final day9 = DateTime(2027, 1, 9, 12, 0);
      final bars = getLast7Days(state, day9);

      expect(state.dailyCounts.containsKey('2027-01-01'), isFalse);
      expect(state.dailyCounts.containsKey('2027-01-02'), isFalse);
      expect(state.dailyCounts.length, 7);
      expect(bars.first.dateKey, '2027-01-03');
      expect(bars.last.dateKey, '2027-01-09');
      expect(bars.every((b) => b.count == 1), isTrue);
    });

    test('computeMajorProgress tính đúng thuật ngữ đã thuộc (correctStreak >= 2)', () {
      const terms = [
        Term(
          id: 's1',
          term: 'Phishing',
          definition: '...',
          major: 'security',
          correctStreak: 2,
        ),
        Term(
          id: 's2',
          term: 'XSS',
          definition: '...',
          major: 'security',
          correctStreak: 3,
        ),
        Term(
          id: 's3',
          term: 'SQLi',
          definition: '...',
          major: 'security',
          correctStreak: 1,
        ),
        Term(
          id: 's4',
          term: 'Firewall',
          definition: '...',
          major: 'security',
          correctStreak: 0,
        ),
      ];

      final sec = computeMajorProgress(terms, 'security');
      expect(sec.mastered, 2);
      expect(sec.total, 4);
      expect(sec.percent, 50);

      final emptyMajor = computeMajorProgress(terms, 'network');
      expect(emptyMajor.mastered, 0);
      expect(emptyMajor.total, 0);
      expect(emptyMajor.ratio, 0.0);
      expect(emptyMajor.percent, 0);
    });
  });
}
