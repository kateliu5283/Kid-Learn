import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/chinese/primer/kangxuan_primer.dart';
import 'package:kid_learn/curriculum/chinese/primer/primer_builder.dart';
import 'package:kid_learn/curriculum/chinese/primer/zhuyin_key_visuals.dart';
import 'package:kid_learn/models/lesson.dart';
import 'package:kid_learn/screens/lesson/preview_screen.dart';
import 'package:kid_learn/widgets/zhuyin_key_points.dart';

void main() {
  test('康軒貓咪重點可拆成聲母、韻母與貓的拼合圖', () {
    final lesson = kKangxuanPrimerLessons.firstWhere((l) => l.title == '貓咪');
    final visual = ZhuyinKeyVisual.tryFromLesson(lesson);
    expect(visual, isNotNull);
    expect(visual!.initials, ['ㄅ', 'ㄆ', 'ㄇ', 'ㄉ']);
    expect(visual.finals, ['ㄧ', 'ㄠ']);
    expect(visual.blend, isNotNull);
    expect(visual.blend!.initial, 'ㄇ');
    expect(visual.blend!.finalSound, 'ㄠ');
    expect(visual.blend!.word, '貓');
    expect(
      visual.extraPoints,
      contains('念的時候嘴巴張開，一個符號一個符號看清楚'),
    );
    expect(
      visual.extraPoints.any((p) => p.contains('是這一課的聲母')),
      isFalse,
    );
    expect(
      visual.extraPoints.any((p) => p.contains('ㄇ＋ㄠ')),
      isFalse,
    );
  });

  test('findBlendExample 優先用韻母例字組成拼合', () {
    const symbols = [
      SymbolCue('ㄇ', '咪', 'ㄇㄧ'),
      SymbolCue('ㄠ', '貓', 'ㄇㄠ'),
      SymbolCue('ㄧ', '衣', 'ㄧ'),
    ];
    final blend = findBlendExample(symbols);
    expect(blend, isNotNull);
    expect(blend!.label, 'ㄇ＋ㄠ＝貓');
  });

  test('非首冊課不會啟用圖文重點', () {
    const lesson = Lesson(
      id: 'other',
      subjectId: 'math',
      grade: 1,
      title: '數到 10',
      summary: '練習',
      content: '1 2 3',
      questions: [],
      keyPoints: ['先數手指'],
    );
    expect(ZhuyinKeyVisual.tryFromLesson(lesson), isNull);
  });

  testWidgets('預習重點頁顯示聲母韻母圖文，不是純文字條', (tester) async {
    final lesson = kKangxuanPrimerLessons.firstWhere((l) => l.title == '貓咪');
    await tester.pumpWidget(MaterialApp(home: PreviewScreen(lesson: lesson)));
    await tester.pumpAndSettle();

    // 預習 → 下一步到「重點」
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();

    expect(find.text('重點'), findsWidgets);
    expect(find.byType(ZhuyinKeyPointsView), findsOneWidget);
    expect(find.text('聲母'), findsWidgets);
    expect(find.text('韻母'), findsWidgets);
    expect(find.text('拼一拼'), findsOneWidget);
    expect(find.text('ㄇ'), findsWidgets);
    expect(find.text('ㄠ'), findsWidgets);
    expect(find.text('貓'), findsWidgets);
    expect(find.textContaining('是這一課的聲母'), findsNothing);
  });
}
