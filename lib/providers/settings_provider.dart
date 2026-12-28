import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/const.dart';

/// Quản lý cài đặt người dùng lưu bằng SharedPreferences (F1, F7).
class SettingsProvider extends ChangeNotifier {
  static const String _selectedMajorKey = 'selected_major';
  static const String _fontScaleKey = 'font_scale';
  static const String _themeModeKey = 'theme_mode';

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

  String? get selectedMajor => _selectedMajor;

  bool get hasSelectedMajor =>
      _selectedMajor != null && AppConst.majors.contains(_selectedMajor);

  double get fontScale => _fontScale;

  ThemeMode get themeMode => _themeMode;

  Future<void> load() async {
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

    notifyListeners();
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
