import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/models/lesson.dart';
import 'package:kid_learn/models/lesson_block.dart';
import 'package:kid_learn/widgets/lesson_teaching_view.dart';
import 'package:kid_learn/widgets/vertical_zhuyin.dart';

void main() {
  const meaning = '指比較近的人或東西・11 畫';

  group('splitZhuyinReading', () {
    test('拆出直排符號與右側聲調', () {
      final parts = splitZhuyinReading('ㄅㄚˋ');
      expect(parts.symbols, ['ㄅ', 'ㄚ']);
      expect(parts.tone, 'ˋ');
    });

    test('輕聲在前也可拆出', () {
      final parts = splitZhuyinReading('˙ㄉㄜ');
      expect(parts.symbols, ['ㄉ', 'ㄜ']);
      expect(parts.tone, '˙');
    });
  });

  Lesson _readerLesson() => const Lesson(
        id: 'phonics-layout-reader',
        subjectId: 'chinese',
        grade: 1,
        title: '生字排版',
        summary: '測注音與例字排版',
        content: '這',
        questions: [],
        teachingBlocks: [
          LessonBlock(kind: LessonBlockKind.heading, text: '生字　這、是'),
          LessonBlock(
            kind: LessonBlockKind.phonics,
            leading: '這',
            text: 'ㄓㄜˋ\n$meaning',
          ),
          LessonBlock(
            kind: LessonBlockKind.phonics,
            leading: '是',
            text: 'ㄕˋ\n表示肯定・9 畫',
          ),
        ],
      );

  Lesson _primerLesson() => const Lesson(
        id: 'phonics-layout-primer',
        subjectId: 'chinese',
        grade: 1,
        title: '複習一',
        summary: '測首冊例字旁注',
        content: 'ㄅ',
        questions: [],
        teachingBlocks: [
          LessonBlock(kind: LessonBlockKind.heading, text: '本課符號　ㄅ、ㄓ'),
          LessonBlock(
            kind: LessonBlockKind.phonics,
            leading: 'ㄅ',
            text: '爸\nㄅㄚˋ',
          ),
          LessonBlock(
            kind: LessonBlockKind.phonics,
            leading: 'ㄓ',
            text: '知\nㄓ',
          ),
        ],
      );

  Future<void> _pump(
    WidgetTester tester, {
    required Size size,
    required Lesson lesson,
    bool compact = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: LessonTeachingView(
              lesson: lesson,
              accent: const Color(0xFFE53935),
              compact: compact,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('生字：國字右側直排注音，說明可橫向閱讀', (tester) async {
    await _pump(
      tester,
      size: const Size(390, 844),
      lesson: _readerLesson(),
      compact: true,
    );

    expect(find.text('注音與例字'), findsOneWidget);
    expect(find.byType(CharWithZhuyin), findsNWidgets(2));
    expect(find.text('這'), findsWidgets);
    expect(find.text('ㄓ'), findsOneWidget);
    expect(find.text('ㄜ'), findsOneWidget);
    expect(find.text('ˋ'), findsWidgets);
    expect(find.text(meaning), findsOneWidget);

    final meaningSize = tester.getSize(find.text(meaning));
    expect(meaningSize.height, lessThan(40));
    expect(meaningSize.width, greaterThan(140));

    // 注音在國字右側，不是上下分行。
    final char = tester.getRect(find.text('這').first);
    final initial = tester.getRect(find.text('ㄓ'));
    expect(initial.left, greaterThan(char.right - 2));
    expect((initial.center.dy - char.center.dy).abs(), lessThan(char.height));
  });

  testWidgets('首冊：大符號在左，例字右側直排注音', (tester) async {
    await _pump(
      tester,
      size: const Size(390, 844),
      lesson: _primerLesson(),
      compact: true,
    );

    expect(find.text('注音與例字'), findsOneWidget);
    expect(find.byType(CharWithZhuyin), findsNWidgets(2));
    expect(find.text('爸'), findsOneWidget);
    expect(find.text('ㄅ'), findsWidgets);

    final symbol = tester.getRect(find.text('ㄅ').first);
    final char = tester.getRect(find.text('爸'));
    // 大符號在左，例字在右。
    expect(char.left, greaterThan(symbol.left));

    // 例字旁的注音直排：取 CharWithZhuyin 內的「ㄅ」。
    final zhuyinBeside = find.descendant(
      of: find.byType(CharWithZhuyin).first,
      matching: find.text('ㄅ'),
    );
    expect(zhuyinBeside, findsOneWidget);
    final beside = tester.getRect(zhuyinBeside);
    expect(beside.left, greaterThan(char.right - 2));
    expect((beside.center.dy - char.center.dy).abs(), lessThan(char.height));

    // 不應再把完整「ㄅㄚˋ」整串橫放在例字下方。
    expect(find.text('ㄅㄚˋ'), findsNothing);
  });

  testWidgets('桌面寬度下例字仍為右側直排注音', (tester) async {
    await _pump(
      tester,
      size: const Size(1024, 768),
      lesson: _primerLesson(),
    );

    expect(find.byType(CharWithZhuyin), findsNWidgets(2));
    final char = tester.getRect(find.text('爸'));
    final beside = tester.getRect(
      find.descendant(
        of: find.byType(CharWithZhuyin).first,
        matching: find.text('ㄅ'),
      ),
    );
    expect(beside.left, greaterThan(char.right - 2));
  });
}
