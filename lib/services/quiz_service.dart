import 'dart:math';

import '../config/const.dart';
import '../models/term.dart';

/// Một câu hỏi trắc nghiệm gồm thuật ngữ cần hỏi, 4 định nghĩa lựa chọn
/// và chỉ số của đáp án đúng trong [options].
class QuizQuestion {
  final Term term;
  final List<String> options;
  final int correctIndex;

  const QuizQuestion({
    required this.term,
    required this.options,
    required this.correctIndex,
  });

  String get correctDefinition => options[correctIndex];
}

const int _optionsPerQuestion = 4;

String _normalizeDefinition(String text) => text.trim().toLowerCase();

/// Sinh bộ câu hỏi trắc nghiệm (B1, B2).
///
/// - Chỉ chọn câu hỏi thuộc [preferredMajor] (nếu `null` thì lấy toàn bộ).
/// - Ưu tiên câu đã từng trả lời sai (`wrongCount > 0`) lên trước, giảm dần
///   theo `wrongCount`, không lặp câu trong cùng lượt.
/// - Mỗi câu có đúng 4 định nghĩa không trùng nhau, ưu tiên đáp án nhiễu cùng
///   ngành; nếu ngành không đủ 4 định nghĩa khác nhau thì bù từ ngành khác.
/// - Trả về danh sách rỗng nếu ngành ưu tiên chưa có thuật ngữ hoặc toàn bộ
///   dữ liệu không đủ 4 định nghĩa khác nhau.
List<QuizQuestion> generateQuiz(
  List<Term> allTerms, {
  String? preferredMajor,
  int maxQuestions = AppConst.dailyGoalQuestions,
  Random? random,
}) {
  if (maxQuestions <= 0 || allTerms.isEmpty) {
    return const [];
  }

  final validTerms =
      allTerms.where((t) => t.definition.trim().isNotEmpty).toList();
  final uniqueDefinitions =
      validTerms.map((t) => _normalizeDefinition(t.definition)).toSet();
  if (uniqueDefinitions.length < _optionsPerQuestion) {
    return const [];
  }

  final candidates = preferredMajor == null
      ? validTerms
      : validTerms.where((t) => t.major == preferredMajor).toList();
  if (candidates.isEmpty) {
    return const [];
  }

  final rng = random ?? Random();

  final wrongTerms = candidates.where((t) => t.wrongCount > 0).toList()
    ..shuffle(rng)
    ..sort((a, b) => b.wrongCount.compareTo(a.wrongCount));
  final otherTerms = candidates.where((t) => t.wrongCount <= 0).toList()
    ..shuffle(rng);

  final selectedTerms = [...wrongTerms, ...otherTerms].take(maxQuestions);
  final questions = <QuizQuestion>[];

  for (final term in selectedTerms) {
    final correctDef = term.definition.trim();
    final usedNormalized = <String>{_normalizeDefinition(correctDef)};
    final distractors = <String>[];

    // Ưu tiên lấy đáp án nhiễu cùng ngành trước.
    final sameMajorPool = validTerms
        .where((t) => t.id != term.id && t.major == term.major)
        .toList()
      ..shuffle(rng);
    for (final candidate in sameMajorPool) {
      if (distractors.length == _optionsPerQuestion - 1) break;
      final def = candidate.definition.trim();
      if (usedNormalized.add(_normalizeDefinition(def))) {
        distractors.add(def);
      }
    }

    // Bù từ các ngành khác nếu ngành hiện tại chưa đủ 4 định nghĩa khác nhau.
    if (distractors.length < _optionsPerQuestion - 1) {
      final otherMajorPool =
          validTerms.where((t) => t.major != term.major).toList()..shuffle(rng);
      for (final candidate in otherMajorPool) {
        if (distractors.length == _optionsPerQuestion - 1) break;
        final def = candidate.definition.trim();
        if (usedNormalized.add(_normalizeDefinition(def))) {
          distractors.add(def);
        }
      }
    }

    if (distractors.length < _optionsPerQuestion - 1) {
      continue;
    }

    final options = [correctDef, ...distractors]..shuffle(rng);
    final correctIndex = options.indexOf(correctDef);
    questions.add(
      QuizQuestion(
        term: term,
        options: List.unmodifiable(options),
        correctIndex: correctIndex,
      ),
    );
  }

  return questions;
}

/// Cập nhật bộ đếm học tập của [term] sau khi trả lời một câu quiz (B2).
///
/// - Trả lời đúng: `correctStreak + 1`, giảm `wrongCount` (không âm).
/// - Trả lời sai: `correctStreak = 0`, `wrongCount + 1`.
Term applyQuizAnswer(Term term, {required bool isCorrect}) {
  if (isCorrect) {
    return term.copyWith(
      correctStreak: term.correctStreak + 1,
      wrongCount: term.wrongCount > 0 ? term.wrongCount - 1 : 0,
    );
  }
  return term.copyWith(
    correctStreak: 0,
    wrongCount: term.wrongCount + 1,
  );
}
