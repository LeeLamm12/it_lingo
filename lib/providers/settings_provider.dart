import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/const.dart';

/// Quản lý cài đặt người dùng lưu bằng SharedPreferences.
/// Mốc 31/12 (F1): mới lưu chuyên ngành; cỡ chữ và sáng/tối làm ở mốc 03/01.
class SettingsProvider extends ChangeNotifier {
  static const String _selectedMajorKey = 'selected_major';

  String? _selectedMajor;

  String? get selectedMajor => _selectedMajor;

  bool get hasSelectedMajor =>
      _selectedMajor != null && AppConst.majors.contains(_selectedMajor);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_selectedMajorKey);
    _selectedMajor =
        (saved != null && AppConst.majors.contains(saved)) ? saved : null;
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
}
