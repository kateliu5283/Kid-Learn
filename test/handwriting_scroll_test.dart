import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/handwriting/character_sets.dart';
import 'package:kid_learn/screens/handwriting/handwriting_canvas.dart';
import 'package:kid_learn/screens/handwriting/handwriting_practice_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('直豎手寫不會把練習頁往下拉，筆畫仍會留下', (tester) async {
    tester.view.physicalSize = const Size(390, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: HandwritingPracticeScreen(set: kCharacterSets.first)),
    );
    await tester.pump();

    final position =
        tester.state<ScrollableState>(find.byType(Scrollable)).position;
    expect(position.maxScrollExtent, greaterThan(40));

    await _slowDrag(
      tester,
      tester.getCenter(find.textContaining('筆劃數')),
      const Offset(0, -120),
    );
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(30));
    final held = position.pixels;

    final canvasRect = tester.getRect(find.byType(HandwritingCanvas));
    final start = canvasRect.center;
    expect(canvasRect.contains(start), isTrue);
    await _slowDrag(tester, start, const Offset(0, 140));
    await tester.pumpAndSettle();

    expect(position.pixels, closeTo(held, 1));
    final undo = tester.widget<InkWell>(
      find.ancestor(of: find.text('上一步'), matching: find.byType(InkWell)),
    );
    expect(undo.onTap, isNotNull);
  });
}

Future<void> _slowDrag(WidgetTester tester, Offset start, Offset delta) async {
  final gesture = await tester.startGesture(start);
  const steps = 12;
  for (var i = 1; i <= steps; i++) {
    await gesture.moveTo(
      start + delta * (i / steps),
      timeStamp: Duration(milliseconds: 40 * i),
    );
    await tester.pump(const Duration(milliseconds: 40));
  }
  await gesture.up();
  await tester.pump(const Duration(milliseconds: 50));
}
