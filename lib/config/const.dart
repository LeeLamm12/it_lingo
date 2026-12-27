import 'package:material_ui/material_ui.dart';

/// Hằng số dùng chung toàn ứng dụng ITLingo.
class AppConst {
  AppConst._();

  static const String appName = 'ITLingo';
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
}

/// Màu sắc và kích thước giao diện dùng chung.
class AppColors {
  AppColors._();

  static const Color seed = Colors.indigo;
  static const Color security = Colors.deepPurple;
  static const Color programming = Colors.teal;
  static const Color network = Colors.blue;
  static const Color favorite = Colors.amber;
  static const Color success = Colors.green;
  static const Color error = Colors.red;

  static Color forMajor(String major) {
    switch (major) {
      case AppConst.majorSecurity:
        return security;
      case AppConst.majorProgramming:
        return programming;
      case AppConst.majorNetwork:
        return network;
      default:
        return seed;
    }
  }
}

class AppSpacing {
  AppSpacing._();

  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double cardRadius = 12.0;
}
