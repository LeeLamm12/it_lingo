import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'config/const.dart';
import 'providers/term_provider.dart';
import 'widgets/term_loader.dart';

void main() {
  runApp(const ItLingoApp());
}

class ItLingoApp extends StatelessWidget {
  const ItLingoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TermProvider()),
      ],
      child: MaterialApp(
        title: AppConst.appName,
        theme: ThemeData(
          colorSchemeSeed: AppColors.seed,
        ),
        darkTheme: ThemeData(
          colorSchemeSeed: AppColors.seed,
          brightness: Brightness.dark,
        ),
        themeMode: ThemeMode.system,
        home: const TermLoader(),
      ),
    );
  }
}
