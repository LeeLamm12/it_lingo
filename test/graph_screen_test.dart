import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:it_lingo/models/term.dart';
import 'package:it_lingo/providers/term_provider.dart';
import 'package:it_lingo/screens/graph_screen.dart';

class _TestTerms extends TermProvider {
  List<Term> _items;

  _TestTerms(this._items);

  @override
  List<Term> get terms => List.unmodifiable(_items);

  void replace(List<Term> items) {
    _items = items;
    notifyListeners();
  }
}

void main() {
  testWidgets('đồ thị cập nhật theo Provider khi sửa hoặc xóa', (tester) async {
    const center = Term(
      id: 'a',
      term: 'Social Engineering',
      definition: 'Mô tả',
      major: 'programming',
      related: ['b'],
    );
    const other = Term(
      id: 'b',
      term: 'Tên rất dài của thuật ngữ liên quan',
      definition: 'Mô tả',
      major: 'network',
    );
    final provider = _TestTerms([center, other]);
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider<TermProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child ?? const SizedBox.shrink(),
          ),
          home: const GraphScreen(termId: 'a'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(center.term), findsOneWidget);
    expect(find.text(other.term), findsOneWidget);
    expect(tester.takeException(), isNull);

    provider.replace([center.copyWith(related: []), other]);
    await tester.pumpAndSettle();
    expect(
      find.text('Chưa có thuật ngữ liên quan để hiển thị.'),
      findsOneWidget,
    );

    provider.replace([]);
    await tester.pumpAndSettle();
    expect(find.text('Thuật ngữ này không còn trong từ điển.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
