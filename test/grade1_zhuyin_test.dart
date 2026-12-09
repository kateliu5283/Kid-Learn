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
  test('一年級練習與測驗用到的國字都有注音', () {
    final lessons = kLessons.where(
      (l) => l.subjectId == 'chinese' && l.grade == 1,
    );
    final missing = <String>{};
    for (final lesson in lessons) {
      for (final step in _practiceStepsOf(lesson)) {
        _collectMissing(step, missing);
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

  test('注音拆成直排符號與右側聲調', () {
    final a = splitZhuyinReading('ㄅㄚˋ');
    expect(a.symbols, ['ㄅ', 'ㄚ']);
    expect(a.tone, 'ˋ');
    final b = splitZhuyinReading('˙ㄉㄜ');
    expect(b.symbols, ['ㄉ', 'ㄜ']);
    expect(b.tone, '˙');
  });

  testWidgets('注音在國字右側而非上方', (tester) async {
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
    // 直排注音：以 VerticalZhuyin／CharWithZhuyin 呈現，不是整串橫在上方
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
