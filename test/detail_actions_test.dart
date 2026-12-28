import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:it_lingo/models/term.dart';
import 'package:it_lingo/providers/term_provider.dart';
import 'package:it_lingo/screens/term_detail_screen.dart';
import 'package:it_lingo/widgets/term_tile.dart';

class _Terms extends TermProvider {
  @override
  List<Term> get terms => const [_term];
}

const _term = Term(
  id: 'pro_a',
  term: 'Algorithm',
  definition: 'Dãy bước giải bài toán.',
  major: 'programming',
  isFavorite: true,
);

void main() {
  testWidgets('Hero mở chi tiết, đọc lại và dừng khi quay lại', (tester) async {
    final calls = <MethodCall>[];
    const channel = MethodChannel('flutter_tts');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return call.method == 'isLanguageAvailable' ? true : 1;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(
      ChangeNotifierProvider<TermProvider>(
        create: (_) => _Terms(),
        child: MaterialApp(
          navigatorObservers: [termDetailRouteObserver],
          home: Builder(
            builder: (context) => Scaffold(
              body: TermTile(
                term: _term,
                enableHero: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const TermDetailScreen(term: _term, animateIcon: true),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Algorithm'));
    await tester.pumpAndSettle();
    expect(find.byType(Hero), findsOneWidget);

    await tester.tap(find.text('Đọc thuật ngữ'));
    await tester.pump();
    await tester.tap(find.text('Đọc thuật ngữ'));
    await tester.pumpAndSettle();
    expect(calls.where((c) => c.method == 'speak'), isNotEmpty);
    expect(
      calls.where((c) => c.method == 'setLanguage').last.arguments,
      'en-US',
    );
    final speakCount = calls.where((c) => c.method == 'speak').length;
    expect(
      calls.where((c) => c.method == 'stop').length,
      greaterThanOrEqualTo(speakCount),
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(calls.last.method, 'stop');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('thiếu giọng en-US hiển thị SnackBar', (tester) async {
    const channel = MethodChannel('flutter_tts');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      return call.method == 'isLanguageAvailable' ? false : 1;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(
      ChangeNotifierProvider<TermProvider>(
        create: (_) => _Terms(),
        child: const MaterialApp(home: TermDetailScreen(term: _term)),
      ),
    );
    await tester.tap(find.text('Đọc thuật ngữ'));
    await tester.pumpAndSettle();
    expect(find.text('Máy chưa có giọng en-US.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
