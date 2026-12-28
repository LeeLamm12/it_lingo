import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:it_lingo/providers/settings_provider.dart';
import 'package:it_lingo/widgets/app_gate.dart';

class _DatedSettings extends SettingsProvider {
  DateTime now = DateTime(2027, 1, 1, 23, 55);

  @override
  Future<void> load({DateTime? now}) => super.load(now: now ?? this.now);

  @override
  Future<void> refreshStreak({DateTime? now}) =>
      super.refreshStreak(now: now ?? this.now);
}

void main() {
  testWidgets('Trở lại app qua ngày mới cập nhật và thông báo streak', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'last_study_date': '2027-01-01',
      'last_goal_date': '2027-01-01',
      'streak': 1,
      'today_count': 10,
    });
    final settings = _DatedSettings();
    var notifications = 0;
    settings.addListener(() => notifications++);
    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsProvider>.value(
        value: settings,
        child: const MaterialApp(home: AppGate()),
      ),
    );
    await tester.pumpAndSettle();
    expect(settings.todayCount, 10);
    expect(settings.streak, 1);

    final before = notifications;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    settings.now = DateTime(2027, 1, 2, 0, 5);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(settings.todayCount, 0);
    expect(settings.streak, 1);
    expect(notifications, greaterThan(before));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    settings.now = DateTime(2027, 1, 3, 8);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(settings.streak, 0);

    await tester.pumpWidget(const SizedBox.shrink());
    final afterDispose = notifications;
    settings.now = DateTime(2027, 1, 4);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(notifications, afterDispose);
    settings.dispose();
  });
}
