import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/const.dart';
import '../services/streak_service.dart';

/// Quản lý cài đặt người dùng và dữ liệu streak lưu bằng SharedPreferences (F1, F7, B3).
class SettingsProvider extends ChangeNotifier {
  static const String _selectedMajorKey = 'selected_major';
  static const String _fontScaleKey = 'font_scale';
  static const String _themeModeKey = 'theme_mode';

  static const String _lastStudyDateKey = 'last_study_date';
  static const String _lastGoalDateKey = 'last_goal_date';
  static const String _streakKey = 'streak';
  static const String _todayCountKey = 'today_count';
  static const String _dailyCountsKey = 'daily_counts';

  static const List<double> fontScalePresets = [0.9, 1.0, 1.15, 1.3];
  static final Map<double, String> fontScaleLabels = {
    0.9: 'Nhỏ',
    1.0: 'Vừa',
    1.15: 'Lớn',
    1.3: 'Rất lớn',
  };

  String? _selectedMajor;
  double _fontScale = 1.0;
  ThemeMode _themeMode = ThemeMode.system;
  StreakState _streakState = const StreakState();

  String? get selectedMajor => _selectedMajor;

  bool get hasSelectedMajor =>
      _selectedMajor != null && AppConst.majors.contains(_selectedMajor);

  double get fontScale => _fontScale;

  ThemeMode get themeMode => _themeMode;

  StreakState get streakState => _streakState;

  int get streak => _streakState.streak;

  int get todayCount => _streakState.todayCount;

  Future<void> load({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();

    final savedMajor = prefs.getString(_selectedMajorKey);
    _selectedMajor = (savedMajor != null && AppConst.majors.contains(savedMajor))
        ? savedMajor
        : null;

    final savedScale = prefs.getDouble(_fontScaleKey);
    _fontScale =
        (savedScale != null && fontScalePresets.contains(savedScale))
            ? savedScale
            : 1.0;

    final savedTheme = prefs.getString(_themeModeKey);
    _themeMode = _decodeThemeMode(savedTheme);

    final rawStreak = StreakState(
      lastStudyDate: prefs.getString(_lastStudyDateKey),
      lastGoalDate: prefs.getString(_lastGoalDateKey),
      streak: prefs.getInt(_streakKey) ?? 0,
      todayCount: prefs.getInt(_todayCountKey) ?? 0,
      dailyCounts: _decodeDailyCounts(prefs.getString(_dailyCountsKey)),
    );

    final normalized = normalizeStreakState(rawStreak, now ?? DateTime.now());
    _streakState = normalized;
    if (!rawStreak.sameAs(normalized)) {
      await _persistStreak(prefs, normalized);
    }

    notifyListeners();
  }

  /// Chuẩn hóa lại streak theo thời điểm hiện tại (khi app để nền qua nửa đêm).
  Future<void> refreshStreak({DateTime? now}) async {
    final normalized = normalizeStreakState(_streakState, now ?? DateTime.now());
    if (normalized.sameAs(_streakState)) return;

    _streakState = normalized;
    final prefs = await SharedPreferences.getInstance();
    await _persistStreak(prefs, normalized);
    notifyListeners();
  }

  /// Ghi nhận 1 câu quiz đã trả lời và lưu ngay vào SharedPreferences.
  Future<void> recordStudyAnswer({DateTime? now}) async {
    final next = applyStudyAnswer(_streakState, now ?? DateTime.now());
    final prefs = await SharedPreferences.getInstance();
    await _persistStreak(prefs, next);
    _streakState = next;
    notifyListeners();
  }

  Future<void> _persistStreak(
    SharedPreferences prefs,
    StreakState state,
  ) async {
    if (state.lastStudyDate != null) {
      await prefs.setString(_lastStudyDateKey, state.lastStudyDate!);
    }
    if (state.lastGoalDate != null) {
      await prefs.setString(_lastGoalDateKey, state.lastGoalDate!);
    }
    await prefs.setInt(_streakKey, state.streak);
    await prefs.setInt(_todayCountKey, state.todayCount);
    await prefs.setString(_dailyCountsKey, jsonEncode(state.dailyCounts));
  }

  Map<String, int> _decodeDailyCounts(String? raw) {
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const {};
      final result = <String, int>{};
      for (final entry in decoded.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is String && value is int && value > 0) {
          result[key] = value;
        }
      }
      return result;
    } catch (_) {
      return const {};
    }
  }

  Future<void> setMajor(String major) async {
    if (!AppConst.majors.contains(major)) {
      throw ArgumentError.value(major, 'major', 'Chuyên ngành không hợp lệ.');
    }
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(_selectedMajorKey, major);
    if (!ok) {
      throw Exception('Không lưu được chuyên ngành vào thiết bị.');
    }
    _selectedMajor = major;
    notifyListeners();
  }

  Future<void> setFontScale(double scale) async {
    if (!fontScalePresets.contains(scale)) {
      throw ArgumentError.value(scale, 'scale', 'Mức cỡ chữ không hợp lệ.');
    }
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setDouble(_fontScaleKey, scale);
    if (!ok) {
      throw Exception('Không lưu được cỡ chữ vào thiết bị.');
    }
    _fontScale = scale;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(_themeModeKey, _encodeThemeMode(mode));
    if (!ok) {
      throw Exception('Không lưu được chế độ giao diện vào thiết bị.');
    }
    _themeMode = mode;
    notifyListeners();
  }

  ThemeMode _decodeThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  String _encodeThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}
