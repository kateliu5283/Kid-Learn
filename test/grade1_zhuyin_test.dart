import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/catalog.dart';
import 'package:kid_learn/curriculum/chinese/grade1_zhuyin.dart';
import 'package:kid_learn/curriculum/chinese/primer/kangxuan_primer.dart';
import 'package:kid_learn/models/lesson.dart';
import 'package:kid_learn/models/lesson_block.dart';
import 'package:kid_learn/widgets/lesson_teaching_view.dart';
import 'package:kid_learn/widgets/vertical_zhuyin.dart';
import 'package:kid_learn/widgets/zhuyin_text.dart';

void main() {
  test('一年級各科練習與測驗用到的國字都有注音', () {
    final lessons = kLessons.where((l) => l.grade == 1);
    final missing = <String>{};
    for (final lesson in lessons) {
      for (final step in _practiceStepsOf(lesson)) {
        _collectMissing(step, missing);
      }
      for (final tip in _tipTextsOf(lesson)) {
        _collectMissing(tip, missing);
      }
      for (final q in lesson.questions) {
        _collectMissing(q.prompt, missing);
        for (final option in q.options) {
          _collectMissing(option, missing);
        }
        if (q.explanation != null) {
          _collectMissing(q.explanation!, missing);
        }
      }
    }
    expect(missing, isEmpty, reason: '缺注音：$missing');
  });

  test('一年級數學課也啟用注音', () {
    final math = kLessons.firstWhere(
      (l) => l.grade == 1 && l.subjectId == 'math',
    );
    expect(lessonNeedsZhuyin(math), isTrue);
  });

  test('注音拆成直排符號與右側聲調', () {
    final a = splitZhuyinReading('ㄅㄚˋ');
    expect(a.symbols, ['ㄅ', 'ㄚ']);
    expect(a.tone, 'ˋ');
    final b = splitZhuyinReading('˙ㄉㄜ');
    expect(b.symbols, ['ㄉ', 'ㄜ']);
    expect(b.tone, '˙');
  });

  testWidgets('注音在國字右側而非上方或下一行', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: ZhuyinText('爸')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final char = tester.getRect(find.text('爸'));
    final zhuyin = tester.getRect(find.byType(VerticalZhuyin));
    // 台灣課本：注音在國字右側，不是上方
    expect(zhuyin.left, greaterThan(char.right - 4));
    expect((zhuyin.center.dy - char.center.dy).abs(), lessThan(char.height));
  });

  testWidgets('首冊注音與例字列：例字右側直排，不上下分行', (tester) async {
    final lesson = kKangxuanPrimerLessons.first;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: LessonTeachingView(
              lesson: lesson,
              accent: const Color(0xFFEF5350),
              showSectionLabels: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 禁止整串橫寫注音掉到例字下一行
    expect(find.text('ㄅㄚˋ'), findsNothing);
    expect(find.byType(CharWithZhuyin), findsWidgets);

    final pair = find.byWidgetPredicate(
      (w) => w is CharWithZhuyin && w.char == '爸' && w.reading == 'ㄅㄚˋ',
    );
    expect(pair, findsWidgets);
    final ba = tester.getRect(
      find.descendant(of: pair.first, matching: find.text('爸')),
    );
    final initial = tester.getRect(
      find.descendant(of: pair.first, matching: find.byType(VerticalZhuyin)),
    );
    expect(initial.left, greaterThan(ba.right - 4));
    expect((initial.center.dy - ba.center.dy).abs(), lessThan(ba.height));
  });

  testWidgets('一年級練習步驟顯示注音', (tester) async {
    final lesson = kKangxuanPrimerLessons.first;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: LessonTeachingView(
              lesson: lesson,
              accent: const Color(0xFFEF5350),
              showSectionLabels: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(lessonNeedsZhuyin(lesson), isTrue);
    expect(find.byType(ZhuyinText), findsWidgets);
    expect(find.text('每'), findsWidgets);
    expect(find.text('遍'), findsWidgets);
    expect(find.byType(CharWithZhuyin), findsWidgets);
    expect(find.byType(VerticalZhuyin), findsWidgets);
  });
}

void _collectMissing(String text, Set<String> missing) {
  for (final rune in text.runes) {
    final ch = String.fromCharCode(rune);
    if (!isHanChar(ch)) continue;
    if (grade1ZhuyinOf(ch) == null) missing.add(ch);
  }
}

List<String> _practiceStepsOf(Lesson lesson) {
  return [
    for (final block in lesson.teachingBlocks)
      if (block.kind == LessonBlockKind.step) block.text,
  ];
}

List<String> _tipTextsOf(Lesson lesson) {
  return [
    for (final block in lesson.teachingBlocks)
      if (block.kind == LessonBlockKind.tip) block.text,
  ];
}
