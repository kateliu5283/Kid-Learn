import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/providers/progress_provider.dart';
import 'package:kid_learn/screens/games/math_blitz_game.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> openSetup(WidgetTester tester, int grade) async {
    SharedPreferences.setMockInitialValues({});
    final progress = ProgressProvider();
    await progress.load();
    await progress.addProfile(name: '小明', grade: grade, avatar: '🦊');
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: progress,
        child: const MaterialApp(home: MathBlitzSetupScreen()),
      ),
    );
    await tester.pump();
  }

  String expression(WidgetTester tester) {
    final text = tester.widget<Text>(find.byWidgetPredicate((widget) {
      return widget is Text &&
          widget.data != null &&
          widget.data!.contains('=');
    }));
    return text.data!;
  }

  Future<void> answerAndAdvance(WidgetTester tester) async {
    final option = find.byWidgetPredicate((widget) {
      return widget is Text &&
          widget.style?.fontSize == 32 &&
          widget.data != null &&
          RegExp(r'^\d+$').hasMatch(widget.data!);
    });
    await tester.tap(option.first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('數學快閃不再自選難度，一年級加法只出 10 以內', (tester) async {
    await openSetup(tester, 1);
    expect(find.text('難度'), findsNothing);
    expect(find.textContaining('一年級'), findsOneWidget);
    expect(find.text('四年級'), findsNothing);

    await tester.tap(find.text('開始挑戰'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('數學快閃 · 一年級'), findsOneWidget);

    for (var i = 0; i < 6; i++) {
      final match =
          RegExp(r'^(\d+) \+ (\d+) = \?$').firstMatch(expression(tester));
      expect(match, isNotNull, reason: expression(tester));
      final a = int.parse(match!.group(1)!);
      final b = int.parse(match.group(2)!);
      expect(a, inInclusiveRange(1, 9));
      expect(b, inInclusiveRange(1, 9));
      await answerAndAdvance(tester);
    }
  });

  testWidgets('六年級加法直接出三位數', (tester) async {
    await openSetup(tester, 6);
    expect(find.textContaining('六年級'), findsOneWidget);
    await tester.tap(find.text('開始挑戰'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final match =
        RegExp(r'^(\d+) \+ (\d+) = \?$').firstMatch(expression(tester));
    expect(match, isNotNull);
    expect(int.parse(match!.group(1)!), inInclusiveRange(100, 500));
    expect(int.parse(match.group(2)!), inInclusiveRange(20, 180));
  });

  testWidgets('題目和答案分開排，畫面不捲動', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> expectFits(Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await openSetup(tester, 1);
      await tester.tap(find.text('開始挑戰'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.byType(Scrollable), findsNothing);

      final question = find.ancestor(
        of: find.byWidgetPredicate((widget) {
          return widget is Text &&
              widget.data != null &&
              widget.data!.contains('= ?');
        }),
        matching: find.byWidgetPredicate((widget) {
          if (widget is! Container) return false;
          final decoration = widget.decoration;
          return decoration is BoxDecoration && decoration.gradient != null;
        }),
      );
      final answers = find.ancestor(
        of: find.byWidgetPredicate((widget) {
          return widget is Text && widget.style?.fontSize == 32;
        }),
        matching: find.byWidgetPredicate((widget) {
          if (widget is! Container) return false;
          final decoration = widget.decoration;
          return decoration is BoxDecoration && decoration.border != null;
        }),
      );
      expect(answers, findsNWidgets(4));
      final questionRect = tester.getRect(question);
      for (var i = 0; i < 4; i++) {
        final answerRect = tester.getRect(answers.at(i));
        expect(
          answerRect.top - questionRect.bottom,
          greaterThanOrEqualTo(12),
          reason: '題目底部和答案頂部重疊',
        );
        expect(answerRect.bottom, lessThanOrEqualTo(size.height + 0.5));
      }
    }

    await expectFits(const Size(1024, 720));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await expectFits(const Size(390, 844));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('一年級若選乘法，只出 5 以內', (tester) async {
    await openSetup(tester, 1);
    await tester.tap(find.text('乘法'));
    await tester.pump();
    await tester.tap(find.text('開始挑戰'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    for (var i = 0; i < 4; i++) {
      final match =
          RegExp(r'^(\d+) × (\d+) = \?$').firstMatch(expression(tester));
      expect(match, isNotNull, reason: expression(tester));
      expect(int.parse(match!.group(1)!), inInclusiveRange(1, 5));
      expect(int.parse(match.group(2)!), inInclusiveRange(1, 5));
      await answerAndAdvance(tester);
    }
  });
}
