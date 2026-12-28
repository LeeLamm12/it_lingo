import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:it_lingo/widgets/entrance_motion.dart';
import 'package:it_lingo/widgets/favorite_button.dart';
import 'package:it_lingo/widgets/progress_ring.dart';

Widget _app(Widget child, {bool disabled = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(
      disableAnimations: disabled,
      textScaler: const TextScaler.linear(1.3),
    ),
    child: Scaffold(body: child),
  ),
);

void main() {
  testWidgets('Chuyển động đầu danh sách không chạy lại khi rebuild', (
    tester,
  ) async {
    Widget list() => EntranceMotion(
      builder: (context, animation) => EntranceItem(
        animation: animation,
        index: 1,
        child: const Text('Thẻ'),
      ),
    );
    await tester.pumpWidget(_app(list()));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_app(list()));
    expect(tester.widget<Opacity>(find.byType(Opacity).last).opacity, 1);
  });

  testWidgets('Tắt chuyển động hiển thị ngay tiến độ và thẻ', (tester) async {
    await tester.pumpWidget(
      _app(
        EntranceMotion(
          builder: (context, animation) => Column(
            children: [
              EntranceItem(
                animation: animation,
                index: 1,
                child: const Text('Thẻ'),
              ),
              const AnimatedProgressRing(
                progress: 0.8,
                color: Colors.blue,
                trackColor: Colors.grey,
              ),
              FavoriteButton(isFavorite: false, onPressed: () {}),
            ],
          ),
        ),
        disabled: true,
      ),
    );
    expect(
      tester.widget<ProgressRing>(find.byType(ProgressRing)).progress,
      0.8,
    );
    await tester.tap(find.byType(FavoriteButton));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Vòng chuyển từ giá trị cũ khi tiến độ đổi', (tester) async {
    Widget ring(double value) => _app(
      AnimatedProgressRing(
        progress: value,
        color: Colors.blue,
        trackColor: Colors.grey,
      ),
    );
    await tester.pumpWidget(ring(0.4));
    await tester.pumpAndSettle();
    await tester.pumpWidget(ring(0.8));
    expect(
      tester.widget<ProgressRing>(find.byType(ProgressRing)).progress,
      0.4,
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<ProgressRing>(find.byType(ProgressRing)).progress,
      0.8,
    );
  });
}
