import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/catalog.dart';
import 'package:kid_learn/screens/lesson/preview_screen.dart';
import 'package:kid_learn/screens/quiz_screen.dart';
import 'package:kid_learn/services/read_aloud.dart';
import 'package:kid_learn/widgets/vocab_tile.dart';
import 'package:provider/provider.dart';
import 'package:kid_learn/providers/progress_provider.dart';

void main() {
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (call) async {
        calls.add(call);
        return 1;
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('flutter_tts'), null);
  });

  test('聽力稿會抽出英文句子和英文選項', () {
    final script = listeningScript(
      '小安在「What Does He Look Like?」：這個句型哪一句正確？',
      const [
        'What time is the moon?',
        'What does he look like?',
        '看起來',
        'Where much it?',
      ],
    );
    expect(script, contains('What Does He Look Like?'));
    expect(script, contains('A. What time is the moon?'));
    expect(script, contains('B. What does he look like?'));
    expect(script.contains('看起來'), isFalse);
  });

  testWidgets('重要字詞的 sentence 保持同一行，並可以播放', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    final lesson = kLessons.firstWhere(
      (item) =>
          item.subjectId == 'english' && item.title == 'What Does He Look Like?',
    );
    await tester.pumpWidget(MaterialApp(home: PreviewScreen(lesson: lesson)));
    await tester.pump();

    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();

    expect(find.text('重要字詞'), findsOneWidget);
    final word = find.text('sentence');
    expect(word, findsOneWidget);
    final box = tester.getRect(word);
    expect(box.width, greaterThan(box.height * 2));

    final tile = find.ancestor(of: word, matching: find.byType(VocabTile));
    await tester.tap(
      find.descendant(of: tile, matching: find.byIcon(Icons.volume_up_rounded)),
    );
    await tester.pump();

    final spoken = calls
        .where((call) => call.method == 'speak')
        .map((call) => call.arguments.toString())
        .join('\n');
    expect(spoken, contains('sentence'));
    expect(spoken.toLowerCase(), contains('what does he look like'));
  });

  testWidgets('英文練習題可以聽題目和選項', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    final lesson = kLessons.firstWhere(
      (item) =>
          item.subjectId == 'english' && item.title == 'What Does He Look Like?',
    );
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ProgressProvider(),
        child: MaterialApp(home: QuizScreen(lesson: lesson)),
      ),
    );
    await tester.pump();

    expect(find.text('聽一聽'), findsOneWidget);
    await tester.tap(find.text('聽一聽'));
    await tester.pump();

    final spoken = calls
        .where((call) => call.method == 'speak')
        .map((call) => call.arguments.toString())
        .join('\n');
    expect(spoken.toLowerCase(), contains('what does he look like'));
  });
}
