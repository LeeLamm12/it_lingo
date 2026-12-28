import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:it_lingo/widgets/home_study_header.dart';
import 'package:it_lingo/widgets/progress_ring.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('Đầu Trang chủ ở màn nhỏ, chữ lớn ${brightness.name}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: const Scaffold(
            body: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
              child: SingleChildScrollView(
                child: HomeStudyHeader(streak: 3, todayCount: 14),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chuỗi học: 3 ngày'), findsOneWidget);
      expect(find.text('14/10 câu hôm nay'), findsOneWidget);
      expect(
        tester.widget<ProgressRing>(find.byType(ProgressRing)).progress,
        1,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
