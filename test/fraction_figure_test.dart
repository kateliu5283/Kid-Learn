import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/math/book5/kangxuan_book.dart';
import 'package:kid_learn/curriculum/math/book9/kangxuan_book.dart';
import 'package:kid_learn/curriculum/math/math_lessons.dart';
import 'package:kid_learn/models/lesson_block.dart';
import 'package:kid_learn/screens/lesson/lesson_study_screen.dart';

void main() {
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (call) async => 1,
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('flutter_tts'), null);
  });

  test('通分單元附上色條圖，小數單元維持文字', () {
    final common = kKangxuanMathBook9Lessons
        .firstWhere((lesson) => lesson.title == '擴分、約分和通分');
    expect(
      common.teachingBlocks
          .where((block) => block.kind == LessonBlockKind.figure)
          .map((block) => block.leading),
      ['common', 'equal'],
    );

    final basic = kKangxuanMathBook5Lessons
        .firstWhere((lesson) => lesson.title == '分數');
    expect(
      basic.teachingBlocks
          .where((block) => block.kind == LessonBlockKind.figure)
          .map((block) => block.leading),
      ['parts', 'size'],
    );

    final decimal = kKangxuanMathBook9Lessons.first;
    expect(decimal.title, '多位小數的加減');
    expect(
      decimal.teachingBlocks
          .where((block) => block.kind == LessonBlockKind.figure)
          .map((block) => block.leading),
      ['decimalColumn'],
    );
  });

  testWidgets('通分課文第一頁看得到 1/2 切成 2/4 再加成 3/4', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    final lesson = kKangxuanMathBook9Lessons
        .firstWhere((item) => item.title == '擴分、約分和通分');
    await tester.pumpWidget(MaterialApp(home: LessonStudyScreen(lesson: lesson)));
    await tester.pump();

    expect(find.text('看圖'), findsOneWidget);
    expect(find.text('通分再相加'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('2/4'), findsOneWidget);
    expect(find.text('3/4'), findsOneWidget);
    expect(find.textContaining('格子不一樣大'), findsOneWidget);

    await tester.tap(find.text('下一頁'));
    await tester.pumpAndSettle();

    expect(find.text('一樣大的分數'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('2/4'), findsOneWidget);
  });

  testWidgets('分數的初步也有平分塗色圖', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    final lesson = kMathLessons.firstWhere((item) => item.id == 'cl-m-2-2-u5');
    await tester.pumpWidget(MaterialApp(home: LessonStudyScreen(lesson: lesson)));
    await tester.pump();

    expect(find.text('平分再塗色'), findsOneWidget);
    expect(find.text('1/4'), findsOneWidget);
  });
}
