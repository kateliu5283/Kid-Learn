import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/models/lesson.dart';
import 'package:kid_learn/models/lesson_block.dart';
import 'package:kid_learn/widgets/lesson_teaching_view.dart';
import 'package:kid_learn/widgets/vertical_zhuyin.dart';
import 'package:kid_learn/widgets/zhuyin_text.dart';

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
          LessonBlock(
            kind: LessonBlockKind.heading,
            text: '本課符號　ㄅ、ㄧㄡ、ㄨㄛ',
          ),
          LessonBlock(
            kind: LessonBlockKind.phonics,
            leading: 'ㄅ',
            text: '爸\nㄅㄚˋ',
          ),
          LessonBlock(
            kind: LessonBlockKind.phonics,
            leading: 'ㄧㄡ',
            text: '有\nㄧㄡˇ',
          ),
          LessonBlock(
            kind: LessonBlockKind.phonics,
            leading: 'ㄨㄛ',
            text: '我\nㄨㄛˇ',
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

  testWidgets('生字：國字右側直排注音，禁止上下分行', (tester) async {
    await _pump(
      tester,
      size: const Size(390, 844),
      lesson: _readerLesson(),
      compact: true,
    );

    expect(find.text('注音與例字'), findsOneWidget);
    expect(find.byType(CharWithZhuyin), findsWidgets);
    expect(find.text('ㄅㄚˋ'), findsNothing);
    expect(find.text(meaning), findsOneWidget);

    final pair = find.byWidgetPredicate(
      (w) => w is CharWithZhuyin && w.char == '這',
    ).first;
    final char = tester.getRect(find.descendant(of: pair, matching: find.text('這')));
    final initial = tester.getRect(
      find.descendant(of: pair, matching: find.byType(VerticalZhuyin)),
    );
    expect(initial.left, greaterThan(char.right - 4));
    expect((initial.center.dy - char.center.dy).abs(), lessThan(char.height));
  });

  testWidgets('首冊：例字右側直排注音，復韻符號不拆行', (tester) async {
    await _pump(
      tester,
      size: const Size(390, 844),
      lesson: _primerLesson(),
      compact: true,
    );

    expect(find.byType(CharWithZhuyin), findsWidgets);
    expect(find.text('ㄅㄚˋ'), findsNothing);
    expect(find.text('ㄧㄡˇ'), findsNothing);

    // 大符號復韻保持單行（同一個 Text 含 ㄧㄡ）
    expect(find.text('ㄧㄡ'), findsWidgets);
    final compound = tester.getSize(find.text('ㄧㄡ').first);
    expect(compound.height, lessThan(40),
        reason: '復韻若被窄寬拆行，高度會明顯變大');

    final char = tester.getRect(find.text('爸'));
    final zhuyinFinder = find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is CharWithZhuyin && w.char == '爸',
      ),
      matching: find.byType(VerticalZhuyin),
    );
    expect(zhuyinFinder, findsOneWidget);
    final beside = tester.getRect(zhuyinFinder);
    expect(beside.left, greaterThan(char.right - 4));
    expect((beside.center.dy - char.center.dy).abs(), lessThan(char.height));
  });

  testWidgets('課文 ZhuyinText：復韻連寫不拆成兩欄', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: ZhuyinText('練習 ㄧㄡ 韻')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ㄧㄡ'), findsOneWidget);
    expect(find.text('ㄧ'), findsNothing);
    expect(find.text('ㄡ'), findsNothing);
  });

  testWidgets('桌面寬度仍為右側緊貼直排', (tester) async {
    await _pump(
      tester,
      size: const Size(1024, 768),
      lesson: _primerLesson(),
    );

    expect(find.byType(CharWithZhuyin), findsWidgets);
    final char = tester.getRect(find.text('有'));
    final beside = tester.getRect(
      find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is CharWithZhuyin && w.char == '有',
        ),
        matching: find.byType(VerticalZhuyin),
      ),
    );
    expect(beside.left, greaterThan(char.right - 4));
  });
}
