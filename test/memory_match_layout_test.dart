import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/screens/games/memory_match_game.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> startGame(
    WidgetTester tester, {
    required Size size,
    String? difficultyLabel,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: MemoryMatchSetupScreen()),
    );
    if (difficultyLabel != null) {
      await tester.tap(find.text(difficultyLabel));
      await tester.pump();
    }
    await tester.tap(find.text('開始遊戲'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  void expectCardsOnScreen(
    WidgetTester tester,
    int count,
    Size size, {
    double minSide = 48,
  }) {
    final icons = find.byIcon(Icons.question_mark);
    expect(icons, findsNWidgets(count));
    expect(find.byType(Scrollable), findsNothing);
    for (var i = 0; i < count; i++) {
      final rect = tester.getRect(
        find.ancestor(of: icons.at(i), matching: find.byType(InkWell)),
      );
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.bottom, lessThanOrEqualTo(size.height + 0.5));
      expect(rect.right, lessThanOrEqualTo(size.width + 0.5));
      expect(rect.shortestSide, greaterThanOrEqualTo(minSide));
    }
  }

  testWidgets('簡單難度的牌全部在同一頁', (tester) async {
    const size = Size(360, 640);
    await startGame(tester, size: size);
    expectCardsOnScreen(tester, 8, size);
  });

  testWidgets('困難難度在小手機直向也不用捲動', (tester) async {
    const size = Size(320, 568);
    await startGame(tester, size: size, difficultyLabel: '困難（8 對）');
    expectCardsOnScreen(tester, 16, size);
  });

  testWidgets('困難難度在橫向短畫面也不用捲動', (tester) async {
    const size = Size(844, 390);
    await startGame(tester, size: size, difficultyLabel: '困難（8 對）');
    expectCardsOnScreen(tester, 16, size, minSide: 72);

    tester.view.physicalSize = const Size(700, 320);
    await tester.pump();
    expectCardsOnScreen(tester, 16, const Size(700, 320), minSide: 56);
  });
}
