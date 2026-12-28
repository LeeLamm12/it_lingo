import '../config/const.dart';
import '../models/term.dart';

/// Dữ liệu theo dõi chuỗi ngày học (streak) và số câu 7 ngày gần nhất (B3).
class StreakState {
  final String? lastStudyDate; // YYYY-MM-DD gần nhất có trả lời quiz
  final String? lastGoalDate; // YYYY-MM-DD gần nhất đạt đủ mục tiêu ngày
  final int streak;
  final int todayCount;
  final Map<String, int> dailyCounts; // Tối đa 7 ngày gần nhất

  const StreakState({
    this.lastStudyDate,
    this.lastGoalDate,
    this.streak = 0,
    this.todayCount = 0,
    this.dailyCounts = const {},
  });

  bool sameAs(StreakState other) {
    if (lastStudyDate != other.lastStudyDate ||
        lastGoalDate != other.lastGoalDate ||
        streak != other.streak ||
        todayCount != other.todayCount ||
        dailyCounts.length != other.dailyCounts.length) {
      return false;
    }
    for (final entry in dailyCounts.entries) {
      if (other.dailyCounts[entry.key] != entry.value) {
        return false;
      }
    }
    return true;
  }
}

/// Dữ liệu một cột trên biểu đồ 7 ngày gần nhất.
class DailyBarData {
  final String dateKey;
  final String label; // T2..T7, CN
  final int count;
  final bool isToday;

  const DailyBarData({
    required this.dateKey,
    required this.label,
    required this.count,
    required this.isToday,
  });
}

/// Tiến độ đã thuộc của một chuyên ngành (B4).
class MajorProgress {
  final String major;
  final int mastered;
  final int total;

  const MajorProgress({
    required this.major,
    required this.mastered,
    required this.total,
  });

  double get ratio => total == 0 ? 0.0 : mastered / total;
  int get percent => (ratio * 100).round();
}

/// Định dạng ngày địa phương thành chuỗi `YYYY-MM-DD`.
String dateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Phân tích chuỗi `YYYY-MM-DD` về `DateTime.utc(y, m, d)` để tính chênh ngày an toàn.
DateTime? _parseDateKey(String? key) {
  if (key == null) return null;
  final parts = key.split('-');
  if (parts.length != 3) return null;
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) return null;
  return DateTime.utc(y, m, d);
}

/// Số ngày lịch từ [fromKey] tới [toKey]. Trả về null nếu khóa không hợp lệ.
int? dayDifference(String? fromKey, String toKey) {
  final from = _parseDateKey(fromKey);
  final to = _parseDateKey(toKey);
  if (from == null || to == null) return null;
  return to.difference(from).inDays;
}

/// Chuẩn hóa nhãn thứ tiếng Việt từ [DateTime.weekday] (1 = T2 ... 7 = CN).
String weekdayLabel(DateTime date) {
  switch (date.weekday) {
    case DateTime.monday:
      return 'T2';
    case DateTime.tuesday:
      return 'T3';
    case DateTime.wednesday:
      return 'T4';
    case DateTime.thursday:
      return 'T5';
    case DateTime.friday:
      return 'T6';
    case DateTime.saturday:
      return 'T7';
    case DateTime.sunday:
      return 'CN';
    default:
      return '';
  }
}

/// Cắt `dailyCounts` chỉ giữ 7 ngày gần nhất tính tới [todayKey].
Map<String, int> _pruneLast7Days(Map<String, int> counts, String todayKey) {
  final pruned = <String, int>{};
  for (final entry in counts.entries) {
    final diff = dayDifference(entry.key, todayKey);
    if (diff != null && diff >= 0 && diff < 7 && entry.value > 0) {
      pruned[entry.key] = entry.value;
    }
  }
  return pruned;
}

/// Chuẩn hóa [state] theo ngày hiện tại [now]:
/// - Qua ngày mới thì đếm lại `todayCount = 0`.
/// - Bỏ qua trọn 1 ngày chưa đạt mục tiêu (chênh từ `lastGoalDate` >= 2)
///   hoặc dữ liệu `lastGoalDate` rỗng/không hợp lệ thì `streak = 0`.
/// - Chỉ giữ lịch sử tối đa 7 ngày gần nhất.
StreakState normalizeStreakState(StreakState state, DateTime now) {
  final today = dateKey(now);
  final studyDiff = dayDifference(state.lastStudyDate, today);
  final goalDiff = dayDifference(state.lastGoalDate, today);

  final normalizedTodayCount =
      (studyDiff == 0 && state.todayCount > 0) ? state.todayCount : 0;

  final normalizedStreak =
      (goalDiff != null && (goalDiff == 0 || goalDiff == 1) && state.streak > 0)
          ? state.streak
          : 0;

  final prunedCounts = _pruneLast7Days(state.dailyCounts, today);

  return StreakState(
    lastStudyDate: state.lastStudyDate,
    lastGoalDate: state.lastGoalDate,
    streak: normalizedStreak,
    todayCount: normalizedTodayCount,
    dailyCounts: prunedCounts,
  );
}

/// Ghi nhận thêm 1 câu quiz đã trả lời ở thời điểm [now].
/// Đúng lúc `todayCount` chạm [dailyGoal] (mặc định 10) thì cộng chuỗi ngày.
StreakState applyStudyAnswer(
  StreakState state,
  DateTime now, {
  int dailyGoal = AppConst.dailyGoalQuestions,
}) {
  final current = normalizeStreakState(state, now);
  final today = dateKey(now);
  final newTodayCount = current.todayCount + 1;

  final newDailyCounts = Map<String, int>.from(current.dailyCounts);
  newDailyCounts[today] = newTodayCount;

  var newStreak = current.streak;
  var newLastGoalDate = current.lastGoalDate;

  // Chỉ tính thêm 1 ngày streak đúng khi đạt mốc mục tiêu và chưa tính hôm nay.
  if (newTodayCount >= dailyGoal && current.lastGoalDate != today) {
    final goalDiff = dayDifference(current.lastGoalDate, today);
    newStreak = (goalDiff == 1 && current.streak > 0) ? current.streak + 1 : 1;
    newLastGoalDate = today;
  }

  return StreakState(
    lastStudyDate: today,
    lastGoalDate: newLastGoalDate,
    streak: newStreak,
    todayCount: newTodayCount,
    dailyCounts: _pruneLast7Days(newDailyCounts, today),
  );
}

/// Lấy mảng 7 ngày liên tiếp từ 6 ngày trước đến hôm nay ([now]).
List<DailyBarData> getLast7Days(StreakState state, DateTime now) {
  final normalized = normalizeStreakState(state, now);
  final todayLocal = DateTime(now.year, now.month, now.day);
  final result = <DailyBarData>[];

  for (var offset = 6; offset >= 0; offset--) {
    final day = DateTime(
      todayLocal.year,
      todayLocal.month,
      todayLocal.day - offset,
    );
    final key = dateKey(day);
    final count = offset == 0
        ? normalized.todayCount
        : (normalized.dailyCounts[key] ?? 0);

    result.add(
      DailyBarData(
        dateKey: key,
        label: weekdayLabel(day),
        count: count,
        isToday: offset == 0,
      ),
    );
  }

  return result;
}

/// Tính tỷ lệ đã thuộc của một chuyên ngành theo quy ước `correctStreak >= 2`.
MajorProgress computeMajorProgress(List<Term> terms, String major) {
  var total = 0;
  var mastered = 0;
  for (final term in terms) {
    if (term.major == major) {
      total++;
      if (term.correctStreak >= 2) {
        mastered++;
      }
    }
  }
  return MajorProgress(
    major: major,
    mastered: mastered,
    total: total,
  );
}
