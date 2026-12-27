import 'package:material_ui/material_ui.dart';

import 'config/const.dart';
import 'screens/main_screen.dart';

void main() {
  runApp(const ItLingoApp());
}

class ItLingoApp extends StatelessWidget {
  const ItLingoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConst.appName,
      theme: ThemeData(
        colorSchemeSeed: AppColors.seed,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: AppColors.seed,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const MainScreen(),
    );
  }
}
