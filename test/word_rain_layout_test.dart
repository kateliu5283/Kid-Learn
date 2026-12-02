import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/screens/games/word_rain_game.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('單字雨的字框和點選範圍夠大，點下去就有反應', (tester) async {
    const size = Size(390, 844);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: WordRainSetupScreen()));
    await tester.tap(find.text('開始遊戲'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final falling = find.byWidgetPredicate((widget) {
      if (widget is! Text) return false;
      return widget.style?.fontSize == 26 &&
          widget.style?.fontWeight == FontWeight.w800;
    });
    expect(falling, findsNWidgets(2));

    final chip = find.ancestor(
      of: falling.first,
      matching: find.byWidgetPredicate(
        (widget) => widget is Container && widget.constraints?.minHeight == 76,
      ),
    );
    final chipRect = tester.getRect(chip);
    expect(chipRect.width, greaterThanOrEqualTo(136));
    expect(chipRect.height, greaterThanOrEqualTo(76));

    final target = find.ancestor(
      of: falling.first,
      matching: find.byType(GestureDetector),
    );
    final targetRect = tester.getRect(target);
    expect(targetRect.width, greaterThanOrEqualTo(size.width / 2 - 1));
    expect(targetRect.height, greaterThanOrEqualTo(88));
    expect(targetRect.left, greaterThanOrEqualTo(0));
    expect(targetRect.right, lessThanOrEqualTo(size.width + 0.5));

    expect(find.text('❤️❤️❤️'), findsOneWidget);
    await tester.tap(target);
    await tester.pump();

    final scored = find.text('1').evaluate().isNotEmpty;
    final stillFullLives = find.text('❤️❤️❤️').evaluate().isNotEmpty;
    expect(scored || !stillFullLives, isTrue);
  });
}
