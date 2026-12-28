import 'package:material_ui/material_ui.dart';

/// Thông tin đầy đủ của một chuyên ngành trong ITLingo.
/// Toàn bộ app lấy danh sách ngành, tên, icon và màu từ [AppConst.majorDefs].
class MajorInfo {
  final String code;
  final String idPrefix;
  final String label;
  final String shortLabel;
  final String description;
  final IconData icon;
  final Color color;
  final Color onContainerLight;
  final Color onContainerDark;

  const MajorInfo({
    required this.code,
    required this.idPrefix,
    required this.label,
    required this.shortLabel,
    required this.description,
    required this.icon,
    required this.color,
    required this.onContainerLight,
    required this.onContainerDark,
  });
}

/// Hằng số dùng chung toàn ứng dụng ITLingo.
class AppConst {
  AppConst._();

  static const String appName = 'ITLingo';
  static const String fontFamily = 'Nunito';
  static const int dailyGoalQuestions = 10;
  static const int maxQrTerms = 20;

  /// Phiên bản dữ liệu mẫu trong `assets/terms.json`.
  /// Mỗi lần thêm dữ liệu vào `terms.json` phải tăng số này.
  static const int seedVersion = 11;

  // Mã 3 chuyên ngành ban đầu (giữ hằng để tiện tham chiếu).
  static const String majorSecurity = 'security';
  static const String majorProgramming = 'programming';
  static const String majorNetwork = 'network';
  static const String majorAi = 'ai';
  static const String majorIot = 'iot';
  static const String majorDatabase = 'database';
  static const String majorCloud = 'cloud';

  /// Nguồn khai báo duy nhất cho toàn bộ 7 chuyên ngành.
  static const List<MajorInfo> majorDefs = [
    MajorInfo(
      code: majorSecurity,
      idPrefix: 'sec_',
      label: 'An ninh mạng',
      shortLabel: 'An ninh',
      description: 'Tấn công, phòng thủ, mật mã và lỗ hổng bảo mật',
      icon: Icons.security_rounded,
      color: Color(0xFF4CAF7F),
      onContainerLight: Color(0xFF1E6A44),
      onContainerDark: Color(0xFF8BE0B2),
    ),
    MajorInfo(
      code: majorProgramming,
      idPrefix: 'pro_',
      label: 'Lập trình',
      shortLabel: 'Lập trình',
      description: 'Thuật toán, cấu trúc dữ liệu và kỹ thuật lập trình',
      icon: Icons.code_rounded,
      color: Color(0xFF9575CD),
      onContainerLight: Color(0xFF563A8F),
      onContainerDark: Color(0xFFCBB7F2),
    ),
    MajorInfo(
      code: majorNetwork,
      idPrefix: 'net_',
      label: 'Mạng máy tính',
      shortLabel: 'Mạng',
      description: 'Giao thức mạng, định tuyến và truyền thông',
      icon: Icons.hub_rounded,
      color: Color(0xFF4A90D9),
      onContainerLight: Color(0xFF1D5696),
      onContainerDark: Color(0xFF8EC5F8),
    ),
    MajorInfo(
      code: majorAi,
      idPrefix: 'ai_',
      label: 'Trí tuệ nhân tạo',
      shortLabel: 'AI',
      description: 'Học máy, mô hình ngôn ngữ và xử lý dữ liệu thông minh',
      icon: Icons.psychology_rounded,
      color: Color(0xFFFF8F00),
      onContainerLight: Color(0xFF9C4F00),
      onContainerDark: Color(0xFFFFC970),
    ),
    MajorInfo(
      code: majorIot,
      idPrefix: 'iot_',
      label: 'Internet vạn vật',
      shortLabel: 'IoT',
      description: 'Cảm biến, thiết bị nhúng và giao tiếp thời gian thực',
      icon: Icons.sensors_rounded,
      color: Color(0xFF00897B),
      onContainerLight: Color(0xFF005A50),
      onContainerDark: Color(0xFF74DBD0),
    ),
    MajorInfo(
      code: majorDatabase,
      idPrefix: 'db_',
      label: 'Cơ sở dữ liệu',
      shortLabel: 'CSDL',
      description: 'SQL, NoSQL, chỉ mục và thiết kế lưu trữ dữ liệu',
      icon: Icons.storage_rounded,
      color: Color(0xFFEC407A),
      onContainerLight: Color(0xFF9C1B4B),
      onContainerDark: Color(0xFFFFA3C2),
    ),
    MajorInfo(
      code: majorCloud,
      idPrefix: 'cloud_',
      label: 'Cloud & DevOps',
      shortLabel: 'Cloud',
      description: 'Điện toán đám mây, container và tự động hóa triển khai',
      icon: Icons.cloud_outlined,
      color: Color(0xFF5C6BC0),
      onContainerLight: Color(0xFF303F9F),
      onContainerDark: Color(0xFFB3BFF7),
    ),
  ];

  static final List<String> majors = List.unmodifiable(
    majorDefs.map((m) => m.code),
  );

  static final Set<String> majorSet = Set.unmodifiable(
    majorDefs.map((m) => m.code),
  );

  static final Map<String, MajorInfo> _majorMap = {
    for (final info in majorDefs) info.code: info,
  };

  static final Map<String, String> majorLabels = Map.unmodifiable({
    for (final info in majorDefs) info.code: info.label,
  });

  static final Map<String, String> majorShortLabels = Map.unmodifiable({
    for (final info in majorDefs) info.code: info.shortLabel,
  });

  static MajorInfo? majorByCode(String code) => _majorMap[code];

  /// Icon đại diện cho từng chuyên ngành.
  static IconData iconForMajor(String major) {
    return _majorMap[major]?.icon ?? Icons.school_rounded;
  }
}

/// Đường dẫn ảnh linh vật trong `assets/images/`.
class AppAssets {
  AppAssets._();

  static const String owlHello = 'assets/images/owl_hello.png';
  static const String owlSearch = 'assets/images/owl_search.png';
  static const String owlHappy = 'assets/images/owl_happy.png';
  static const String owlCelebrate = 'assets/images/owl_celebrate.png';
  static const String owlThink = 'assets/images/owl_think.png';
}

/// Màu sắc dùng chung theo bảng màu thiết kế ITLingo.
class AppColors {
  AppColors._();

  // Màu hệ thống.
  static const Color primary = Color(0xFF1F4E79);
  static const Color secondary = Color(0xFF4A90D9);
  static const Color softBackground = Color(0xFFCFE3F8);
  static const Color scaffoldLight = Color(0xFFEEF5FC);
  static const Color textDark = Color(0xFF263238);
  static const Color borderLight = Color(0xFFDFEAF5);

  // Màu cho chế độ tối (đảm bảo độ tương phản chữ và viền).
  static const Color primaryDark = Color(0xFF7FB8F0);
  static const Color primaryContainerDark = Color(0xFF1B3552);
  static const Color scaffoldDark = Color(0xFF0E1722);
  static const Color cardDark = Color(0xFF162333);
  static const Color borderDark = Color(0xFF26394F);
  static const Color textLight = Color(0xFFE8EEF5);

  // Màu trạng thái.
  static const Color favorite = Color(0xFFE53935);
  static const Color success = Color(0xFF4CAF7F);
  static const Color error = Color(0xFFF44336);

  /// Màu chữ trạng thái thành công đủ tương phản trên nền sáng/tối.
  static Color successText(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFF8BE0B2)
        : const Color(0xFF1E6A44);
  }

  /// Màu gốc của chuyên ngành (đọc từ [AppConst.majorDefs]).
  static Color forMajor(String major) {
    return AppConst.majorByCode(major)?.color ?? primary;
  }

  /// Nền màu nhạt theo ngành, tự thích ứng sáng/tối.
  static Color majorContainer(String major, Brightness brightness) {
    final base = forMajor(major);
    final alpha = brightness == Brightness.dark ? 0.22 : 0.14;
    return base.withValues(alpha: alpha);
  }

  /// Màu chữ/icon đủ tương phản (>= 4.5:1) khi đặt trên nền nhạt của ngành.
  static Color onMajorContainer(String major, Brightness brightness) {
    final info = AppConst.majorByCode(major);
    if (info == null) {
      return brightness == Brightness.dark ? primaryDark : primary;
    }
    return brightness == Brightness.dark
        ? info.onContainerDark
        : info.onContainerLight;
  }
}

class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double cardRadius = 16.0;
  static const double iconBoxRadius = 12.0;
}
