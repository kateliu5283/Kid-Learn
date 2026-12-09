import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/models/lesson.dart';
import 'package:kid_learn/models/lesson_block.dart';
import 'package:kid_learn/widgets/lesson_teaching_view.dart';
import 'package:kid_learn/widgets/vertical_zhuyin.dart';


void main() {
  const meaning = '指比較近的人或東西・11 畫';

  Lesson _lesson() => const Lesson(
        id: 'phonics-layout',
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

  Future<void> _pump(
    WidgetTester tester, {
    required Size size,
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
              lesson: _lesson(),
              accent: const Color(0xFFE53935),
              compact: compact,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('注音與例字每列一個字，說明可橫向閱讀（手機）', (tester) async {
    await _pump(tester, size: const Size(390, 844), compact: true);

    expect(find.text('注音與例字'), findsOneWidget);
    expect(find.text('這'), findsWidgets);
    expect(find.text('是'), findsWidgets);
    expect(find.text(meaning), findsOneWidget);
    expect(find.text('表示肯定・9 畫'), findsOneWidget);

    // 窄卡直向硬換行時說明會堆成多行（高度 > 80）；全寬列應接近單行。
    final meaningSize = tester.getSize(find.text(meaning));
    expect(meaningSize.height, lessThan(40));
    expect(meaningSize.width, greaterThan(140));

    // 標題也會拆成注音字；取最後兩個生字列（這、是）。
    final chars = find.byType(CharWithZhuyin);
    expect(chars.evaluate().length, greaterThanOrEqualTo(2));
    final count = chars.evaluate().length;
    final firstChar = tester.getTopLeft(chars.at(count - 2));
    final secondChar = tester.getTopLeft(chars.at(count - 1));
    expect(secondChar.dy, greaterThan(firstChar.dy + 20));
  });

  testWidgets('注音與例字每列一個字，說明可橫向閱讀（桌面）', (tester) async {
    await _pump(tester, size: const Size(1024, 768));

    expect(find.text(meaning), findsOneWidget);
    final meaningSize = tester.getSize(find.text(meaning));
    expect(meaningSize.height, lessThan(40));
    expect(meaningSize.width, greaterThan(140));

    final chars = find.byType(CharWithZhuyin);
    expect(chars.evaluate().length, greaterThanOrEqualTo(2));
    final count = chars.evaluate().length;
    final firstChar = tester.getTopLeft(chars.at(count - 2));
    final secondChar = tester.getTopLeft(chars.at(count - 1));
    expect(secondChar.dy, greaterThan(firstChar.dy + 20));
  });
}
