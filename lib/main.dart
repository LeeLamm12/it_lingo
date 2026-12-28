import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'config/app_theme.dart';
import 'config/const.dart';
import 'providers/settings_provider.dart';
import 'providers/term_provider.dart';
import 'screens/term_detail_screen.dart';
import 'widgets/app_gate.dart';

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
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            navigatorObservers: [termDetailRouteObserver],
            title: AppConst.appName,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(settings.fontScale)),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const AppGate(),
          );
        },
      ),
    );
  }
}
