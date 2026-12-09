import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/catalog.dart';
import 'package:kid_learn/curriculum/pictures/lesson_pictures.dart';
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

  test('數學、自然、社會、英語每一課都有圖', () {
    final missing = <String>[];
    for (final lesson in kLessons) {
      if (!const {'math', 'science', 'social', 'english'}.contains(lesson.subjectId)) {
        continue;
      }
      final pictures = lessonPictureBlocks(
        subjectId: lesson.subjectId,
        title: lesson.title,
        text: '${lesson.summary}\n${lesson.content}',
      );
      if (pictures.isEmpty) {
        missing.add('${lesson.subjectId}｜${lesson.grade}｜${lesson.title}');
      }
      for (final picture in pictures) {
        expect(picture.kind, LessonBlockKind.figure, reason: lesson.title);
        expect(picture.leading, isNotEmpty, reason: lesson.title);
        expect(picture.text, isNotEmpty, reason: lesson.title);
      }
    }
    expect(missing, isEmpty, reason: missing.join('\n'));
  });

  test('圖要對得上單元，不能拿分數圖去講形狀', () {
    String scene(String subject, String title) {
      return lessonPictureBlocks(subjectId: subject, title: title).first.leading!;
    }

    expect(scene('math', '三角形'), 'shapes');
    expect(scene('math', '角度'), 'angle');
    expect(scene('math', '圓形圖'), 'chart');
    expect(scene('math', '幾時幾分'), 'clock');
    expect(scene('math', '公里'), 'road');
    expect(scene('math', '2、5、4、8 的乘法'), 'mul');
    expect(scene('math', '數到 10'), 'countTen');
    expect(scene('math', '10 以內的數'), 'countTen');
    expect(scene('math', '數到 30'), 'place');
    expect(scene('math', '100 以內的數'), 'place');
    expect(scene('science', '好玩的磁鐵'), 'magnet');
    expect(scene('science', '能源與永續'), 'earth');
    expect(scene('science', '水生生物與環境'), 'chain');
    expect(scene('social', '我的家庭'), 'family');
    expect(scene('social', '臺灣的位置'), 'compass');
    expect(scene('english', 'What Time Is It?'), 'clock');
    expect(scene('english', 'I Like Apples'), 'food');
  });

  test('數到 10 不出現進位或十位個位文案', () {
    for (final title in ['數到 10', '10 以內的數']) {
      final pictures = lessonPictureBlocks(subjectId: 'math', title: title);
      expect(pictures, isNotEmpty, reason: title);
      final picture = pictures.first;
      expect(picture.leading, 'countTen', reason: title);
      expect(picture.title, '數到 10', reason: title);
      expect(picture.text, isNot(contains('進一')), reason: title);
      expect(picture.text, isNot(contains('個十')), reason: title);
      expect(picture.text, contains('數到 10'), reason: title);
    }
  });

  testWidgets('乘法、磁鐵、家庭、英文時間的課文第一頁是圖', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    final cases = [
      ('math', '乘法', '幾個幾'),
      ('science', '好玩的磁鐵', '磁鐵的兩端'),
      ('social', '我的家庭', '我和別人'),
      ('english', 'What Time Is It?', '現在幾點'),
    ];
    for (final item in cases) {
      final lesson = kLessons.firstWhere(
        (lesson) => lesson.subjectId == item.$1 && lesson.title == item.$2,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: LessonStudyScreen(key: ValueKey(lesson.id), lesson: lesson),
        ),
      );
      await tester.pump();
      expect(find.text('看圖'), findsOneWidget, reason: item.$2);
      expect(find.text(item.$3), findsOneWidget, reason: item.$2);
    }
  });
}
