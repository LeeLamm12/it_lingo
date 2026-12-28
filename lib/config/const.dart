import 'package:material_ui/material_ui.dart';

/// Hằng số dùng chung toàn ứng dụng ITLingo.
class AppConst {
  AppConst._();

  static const String appName = 'ITLingo';
  static const String fontFamily = 'Nunito';
  static const int dailyGoalQuestions = 10;
  static const int maxQrTerms = 20;

  // Mã chuyên ngành (khớp với Term.major và validMajors ở lib/models/term.dart).
  static const String majorSecurity = 'security';
  static const String majorProgramming = 'programming';
  static const String majorNetwork = 'network';

  static const List<String> majors = [
    majorSecurity,
    majorProgramming,
    majorNetwork,
  ];

  static const Map<String, String> majorLabels = {
    majorSecurity: 'An ninh mạng',
    majorProgramming: 'Lập trình',
    majorNetwork: 'Mạng máy tính',
  };

  /// Icon đại diện cho từng chuyên ngành.
  static IconData iconForMajor(String major) {
    switch (major) {
      case majorSecurity:
        return Icons.security_rounded;
      case majorProgramming:
        return Icons.code_rounded;
      case majorNetwork:
        return Icons.hub_rounded;
      default:
        return Icons.school_rounded;
    }
  }
}

/// Đường dẫn ảnh linh vật trong `assets/images/`.
class AppAssets {
  AppAssets._();

  static const String owlHello = 'assets/images/owl_hello.png';
  static const String owlSearch = 'assets/images/owl_search.png';
  static const String owlHappy = 'assets/images/owl_happy.png';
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

  // Màu chuyên ngành (theo đúng bảng màu yêu cầu).
  static const Color security = Color(0xFF4CAF7F);
  static const Color programming = Color(0xFF9575CD);
  static const Color network = Color(0xFF4A90D9);

  // Màu trạng thái.
  static const Color favorite = Color(0xFFE53935);
  static const Color success = Color(0xFF4CAF7F);
  static const Color error = Color(0xFFF44336);

  /// Màu gốc của chuyên ngành.
  static Color forMajor(String major) {
    switch (major) {
      case AppConst.majorSecurity:
        return security;
      case AppConst.majorProgramming:
        return programming;
      case AppConst.majorNetwork:
        return network;
      default:
        return primary;
    }
  }

  /// Nền màu nhạt theo ngành, tự thích ứng sáng/tối.
  static Color majorContainer(String major, Brightness brightness) {
    final base = forMajor(major);
    final alpha = brightness == Brightness.dark ? 0.22 : 0.14;
    return base.withValues(alpha: alpha);
  }

  /// Màu chữ/icon đủ tương phản (>= 4.5:1) khi đặt trên nền nhạt của ngành.
  static Color onMajorContainer(String major, Brightness brightness) {
    if (brightness == Brightness.dark) {
      switch (major) {
        case AppConst.majorSecurity:
          return const Color(0xFF8BE0B2);
        case AppConst.majorProgramming:
          return const Color(0xFFCBB7F2);
        case AppConst.majorNetwork:
          return const Color(0xFF8EC5F8);
        default:
          return primaryDark;
      }
    }

    switch (major) {
      case AppConst.majorSecurity:
        return const Color(0xFF1E6A44);
      case AppConst.majorProgramming:
        return const Color(0xFF563A8F);
      case AppConst.majorNetwork:
        return const Color(0xFF1D5696);
      default:
        return primary;
    }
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
