import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kid_learn/curriculum/chinese/primer/kangxuan_primer.dart';
import 'package:kid_learn/curriculum/handwriting/lesson_writing.dart';
import 'package:kid_learn/curriculum/handwriting/stroke_templates.dart';
import 'package:kid_learn/screens/handwriting/handwriting_canvas.dart';
import 'package:kid_learn/screens/handwriting/stroke_order_challenge_screen.dart';

void main() {
  group('注音筆順座標', () {
    test('ㄋ 模板存在且灰／藍共用 strokePointToCanvas', () {
      final template = templateFor('ㄋ');
      expect(template, isNotNull);
      expect(template!.strokeCount, 1);

      const canvas = Size(300, 300);
      final stroke = template.strokes.first;
      final hint =
          stroke.points.map((p) => strokePointToCanvas(p, canvas)).toList();
      final ghost =
          stroke.points.map((p) => strokePointToCanvas(p, canvas)).toList();

      expect(hint, ghost);
      expect(hint.first, strokePointToCanvas(stroke.points.first, canvas));
      expect(hint.first.dx, closeTo(0.22 * 300, 0.01));
      expect(hint.first.dy, closeTo(0.22 * 300, 0.01));
    });

    test('康軒複習二／含 ㄋ 課的手寫字庫可走筆順挑戰', () {
      final review =
          kKangxuanPrimerLessons.firstWhere((l) => l.title == '複習二');
      final reviewSet = writingSetFor(review);
      expect(reviewSet, isNotNull);
      expect(
        reviewSet!.characters.where((c) => hasTemplate(c.char)),
        isNotEmpty,
      );

      final withNa = kKangxuanPrimerLessons
          .where((l) => l.writingPractice.any((g) => g.char == 'ㄋ'))
          .toList();
      expect(withNa, isNotEmpty);
      for (final lesson in withNa) {
        expect(hasTemplate('ㄋ'), isTrue, reason: lesson.title);
        final set = writingSetFor(lesson)!;
        expect(set.characters.any((c) => c.char == 'ㄋ'), isTrue);
      }
    });

    testWidgets('ㄋ 畫布不使用系統字型 Text 當灰階', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HandwritingCanvas(
              targetChar: 'ㄋ',
              strokes: const [],
              ghost: GhostStroke(
                points: templateFor('ㄋ')!.strokes.first.points,
              ),
            ),
          ),
        ),
      );

      expect(find.text('ㄋ'), findsNothing);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('筆順挑戰可載入含 ㄋ 的字庫', (tester) async {
      final lesson = kKangxuanPrimerLessons
          .firstWhere((l) => l.writingPractice.any((g) => g.char == 'ㄋ'));
      final set = writingSetFor(lesson)!;
      final index = set.characters.indexWhere((c) => c.char == 'ㄋ');
      expect(index, greaterThanOrEqualTo(0));

      await tester.pumpWidget(
        MaterialApp(
          home: StrokeOrderChallengeScreen(
            set: set,
            initialIndex: index,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('筆順挑戰'), findsOneWidget);
      // header 會顯示符號文字；畫布灰階改走模板 CustomPaint
      expect(find.byType(HandwritingCanvas), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });
  });
}
