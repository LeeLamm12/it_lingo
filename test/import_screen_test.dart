import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:it_lingo/models/term.dart';
import 'package:it_lingo/providers/term_provider.dart';
import 'package:it_lingo/screens/import_screen.dart';
import 'package:it_lingo/screens/imported_terms_screen.dart';
import 'package:it_lingo/services/api_service.dart';

class _FakeApi extends ApiService {
  final List<Future<List<Term>>> responses;
  int calls = 0;

  _FakeApi(this.responses)
    : super(client: MockClient((_) async => http.Response('', 500)));

  @override
  Future<List<Term>> fetchTerms() => responses[calls++];
}

class _FakeTerms extends TermProvider {
  final List<Term> items;
  bool fail = false;
  int saves = 0;

  _FakeTerms(this.items);

  @override
  List<Term> get terms => List.unmodifiable(items);

  void refresh() => notifyListeners();

  @override
  Future<List<String>> saveDownloadedTermIds(List<Term> terms) async {
    saves++;
    if (fail) throw StateError('Lỗi lưu');
    final ids = <String>[];
    for (final term in terms) {
      if (!items.any((item) => item.id == term.id)) {
        items.add(term);
        ids.add(term.id);
      }
    }
    notifyListeners();
    return ids;
  }
}

const _old = Term(
  id: 'a',
  term: 'Cũ',
  definition: 'Định nghĩa cũ',
  major: 'programming',
);
const _new = Term(
  id: 'b',
  term: 'Mới',
  definition: 'Định nghĩa mới',
  major: 'programming',
);

Widget _app(_FakeApi api, _FakeTerms terms) =>
    ChangeNotifierProvider<TermProvider>.value(
      value: terms,
      child: MaterialApp(
        theme: ThemeData(brightness: Brightness.dark),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: ImportScreen(apiService: api),
      ),
    );

void main() {
  testWidgets('Tải, lỗi, thử lại và rỗng', (tester) async {
    final pending = Completer<List<Term>>();
    final api = _FakeApi([pending.future, Future.value([])]);
    await tester.pumpWidget(_app(api, _FakeTerms([])));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.completeError(
      const ApiServiceException('Không kết nối được mạng.'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Không kết nối được mạng.'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có thuật ngữ để nhập.'), findsOneWidget);
    expect(api.calls, 2);
    api.close();
  });

  testWidgets('Đánh dấu, lưu lỗi rồi lưu mới và khóa nút', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = _FakeApi([
      Future.value([_old, _new]),
    ]);
    final terms = _FakeTerms([_old])..fail = true;
    await tester.pumpWidget(_app(api, terms));
    await tester.pumpAndSettle();
    expect(find.text('Đã có'), findsOneWidget);
    await tester.tap(find.text('Lưu 1 mục đã chọn'));
    await tester.pumpAndSettle();
    expect(
      find.text('Không lưu được thuật ngữ. Vui lòng thử lại.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    terms.fail = false;
    await tester.tap(find.text('Lưu 1 mục đã chọn'));
    await tester.pumpAndSettle();
    expect(find.text('Đã lưu 1 thuật ngữ mới.'), findsOneWidget);
    expect(find.text('0 thuật ngữ mới'), findsOneWidget);
    expect(find.text('Đã có'), findsNWidgets(2));
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );
    expect(terms.saves, 2);
    expect(api.calls, 1);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Xem'));
    await tester.pumpAndSettle();
    expect(find.byType(ImportedTermsScreen), findsOneWidget);
    expect(find.text('Mới'), findsOneWidget);
    expect(find.text('Cũ'), findsNothing);
    terms.items[1] = _new.copyWith(term: 'Đã sửa', isFavorite: true);
    terms.refresh();
    await tester.pumpAndSettle();
    expect(find.text('Đã sửa'), findsOneWidget);
    terms.items.removeWhere((t) => t.id == _new.id);
    terms.refresh();
    await tester.pumpAndSettle();
    expect(find.text('Không còn thuật ngữ để hiển thị.'), findsOneWidget);
    api.close();
  });

  testWidgets('Bỏ chọn giữ nguyên khi rebuild, mục đã có chỉ xem được', (
    tester,
  ) async {
    final api = _FakeApi([
      Future.value([_old, _new]),
    ]);
    final terms = _FakeTerms([_old]);
    await tester.pumpWidget(_app(api, terms));
    await tester.pumpAndSettle();
    expect(find.text('1 thuật ngữ mới'), findsOneWidget);
    final checks = find.byType(Checkbox);
    expect(tester.widget<Checkbox>(checks.first).onChanged, isNull);
    await tester.tap(checks.last);
    await tester.pumpAndSettle();
    terms.refresh();
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(checks.last).value, isFalse);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );
    await tester.tap(find.text('Cũ'));
    await tester.pumpAndSettle();
    expect(find.text('Định nghĩa cũ'), findsOneWidget);
    expect(find.text('Nguồn'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn tất cả'));
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(checks.first).value, isFalse);
    expect(tester.widget<Checkbox>(checks.last).value, isTrue);
    await tester.tap(find.text('Bỏ chọn'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );
    expect(api.calls, 1);
    api.close();
  });
}
