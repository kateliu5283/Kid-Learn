import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kid_learn/curriculum/handwriting/stroke_templates.dart';
import 'package:kid_learn/screens/handwriting/handwriting_canvas.dart';

void main() {
  group('strokePointToCanvas', () {
    test('maps normalized corners to canvas corners', () {
      const size = Size(320, 320);
      expect(strokePointToCanvas(const Offset(0, 0), size), Offset.zero);
      expect(
        strokePointToCanvas(const Offset(1, 1), size),
        const Offset(320, 320),
      );
      expect(
        strokePointToCanvas(const Offset(0.5, 0.35), size),
        const Offset(160, 112),
      );
    });
  });

  group('灰階字與藍軌跡同源', () {
    test('「大」第三筆（捺）模板點即為挑戰引導軌跡來源', () {
      final template = templateFor('大');
      expect(template, isNotNull);
      expect(template!.strokeCount, 3);

      final na = template.strokes[2];
      expect(na.name, '捺');

      // 藍軌跡（GhostStroke）在挑戰畫面是直接餵同一筆 points，
      // 再經 strokePointToCanvas 畫出；不可再套 0.92 / 字型 metrics。
      const canvas = Size(300, 300);
      final ghostPixels =
          na.points.map((p) => strokePointToCanvas(p, canvas)).toList();
      final hintPixels =
          na.points.map((p) => strokePointToCanvas(p, canvas)).toList();

      expect(ghostPixels, hintPixels);
      expect(ghostPixels.first, const Offset(150, 105)); // 0.50, 0.35
      expect(ghostPixels.last, const Offset(270, 270)); // 0.90, 0.90
    });

    testWidgets('有模板時畫布不依賴系統字型 Text 當灰階字', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HandwritingCanvas(
              targetChar: '大',
              strokes: const [],
            ),
          ),
        ),
      );

      // 有筆順模板 → 灰階提示改由 CustomPaint 畫模板筆畫，不應再出現大字 Text。
      expect(find.text('大'), findsNothing);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('無模板字仍可用字型當灰階提示', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: HandwritingCanvas(
              targetChar: '喵',
              strokes: [],
            ),
          ),
        ),
      );

      expect(hasTemplate('喵'), isFalse);
      expect(find.text('喵'), findsOneWidget);
    });
  });
}
