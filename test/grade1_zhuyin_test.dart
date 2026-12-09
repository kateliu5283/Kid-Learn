import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/catalog.dart';
import 'package:kid_learn/curriculum/chinese/grade1_zhuyin.dart';
import 'package:kid_learn/curriculum/chinese/primer/kangxuan_primer.dart';
import 'package:kid_learn/models/lesson.dart';
import 'package:kid_learn/models/lesson_block.dart';
import 'package:kid_learn/widgets/lesson_teaching_view.dart';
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
    expect(find.text('ㄇㄟˇ'), findsWidgets); // 每
    expect(find.text('ㄅㄧㄢˋ'), findsWidgets); // 遍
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
