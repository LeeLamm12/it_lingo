import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:it_lingo/config/const.dart';
import 'package:it_lingo/models/term.dart';
import 'package:it_lingo/providers/settings_provider.dart';
import 'package:it_lingo/providers/term_provider.dart';
import 'package:it_lingo/screens/main_screen.dart';

class _QuizTerms extends TermProvider {
  final items = [
    for (var i = 1; i <= 4; i++)
      Term(
        id: 'p$i',
        term: 'Term $i',
        definition: 'Định nghĩa $i',
        major: 'programming',
      ),
  ];
  int answers = 0;

  @override
  bool get isLoaded => true;

  @override
  List<Term> get terms => items;

  @override
  Future<void> recordQuizAnswer(
    Term term, {
    required bool isCorrect,
    Future<void> Function()? onRecorded,
  }) async {
    answers++;
    await onRecorded?.call();
  }
}

void main() {
  testWidgets('Phản hồi, làm lại và về Trang chủ ở màn nhỏ chữ lớn', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final terms = _QuizTerms();
    final settings = SettingsProvider();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<TermProvider>.value(value: terms),
          ChangeNotifierProvider<SettingsProvider>.value(value: settings),
        ],
        child: MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: const MainScreen(),
        ),
      ),
    );
    await tester.tap(find.text('Học'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      final question = tester
          .widgetList<Text>(find.byType(Text))
          .map((w) => w.data ?? '')
          .firstWhere((s) => s.endsWith(' là gì?'));
      final term = terms.items.firstWhere(
        (t) => '${t.term} là gì?' == question,
      );
      final answer = i == 0
          ? terms.items.firstWhere((t) => t.id != term.id).definition
          : term.definition;
      await tester.ensureVisible(find.text(answer));
      await tester.tap(find.text(answer));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle_rounded), findsWidgets);
      expect(
        find.byIcon(Icons.cancel_rounded),
        i == 0 ? findsOneWidget : findsNothing,
      );
      final image = tester.widget<Image>(find.byType(Image).first);
      expect(
        (image.image as AssetImage).assetName,
        i == 0 ? AppAssets.owlThink : AppAssets.owlCelebrate,
      );
      await tester.tap(find.text(answer), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(terms.answers, i + 1);
      await tester.tap(find.text(i == 3 ? 'Xem kết quả' : 'Câu tiếp'));
      await tester.pumpAndSettle();
    }
    expect(find.text('3 / 4 câu đúng'), findsOneWidget);
    expect(settings.todayCount, 4);
    await tester.ensureVisible(find.text('Làm lại'));
    await tester.tap(find.text('Làm lại'));
    await tester.pumpAndSettle();
    expect(find.text('Câu tiếp'), findsOneWidget);
    expect(find.text('3 / 4 câu đúng'), findsNothing);
    expect(find.byIcon(Icons.cancel_rounded), findsNothing);
    // Hoàn thành lượt mới để kiểm tra nút về Trang chủ.
    for (var i = 0; i < 4; i++) {
      final answer = find.text('Định nghĩa 1');
      await tester.ensureVisible(answer);
      await tester.tap(answer);
      await tester.pumpAndSettle();
      await tester.tap(find.text(i == 3 ? 'Xem kết quả' : 'Câu tiếp'));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(find.text('Về trang chủ'));
    await tester.tap(find.text('Về trang chủ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Học'));
    await tester.pumpAndSettle();
    expect(find.text('Câu tiếp'), findsOneWidget);
    expect(find.text('Về trang chủ'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
