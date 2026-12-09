import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/catalog.dart';
import 'package:kid_learn/curriculum/chinese/primer/kangxuan_primer.dart';
import 'package:kid_learn/curriculum/lesson_quiz_session.dart';
import 'package:kid_learn/models/lesson.dart';
import 'package:kid_learn/providers/progress_provider.dart';
import 'package:kid_learn/screens/handwriting/handwriting_hub_screen.dart';
import 'package:kid_learn/screens/lesson/lesson_study_screen.dart';
import 'package:kid_learn/screens/lesson/open_lesson.dart';
import 'package:kid_learn/screens/lesson_detail_screen.dart';
import 'package:kid_learn/screens/quiz_screen.dart';
import 'package:kid_learn/widgets/zhuyin_text.dart';
import 'package:provider/provider.dart';


Finder _textOrZhuyin(String value) {
  // 一年級畫面用 ZhuyinText；只認外層，避免 CharWithZhuyin／SymbolLabel
  // 內的 Text 與整句重複命中，讓 ancestor(InkWell) 變成多個。
  return find.byWidgetPredicate(
    (widget) =>
        (widget is ZhuyinText && widget.text == value) ||
        (widget is Text && widget.data == value),
  );
}

Finder _quizOption(String value) {
  return find.byWidgetPredicate(
    (widget) => widget is ZhuyinText && widget.text == value,
  );
}

Finder _zhuyinContaining(String needle) {
  return find.byWidgetPredicate(
    (widget) => widget is ZhuyinText && widget.text.contains(needle),
  );
}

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

  testWidgets('複習一沒有本課生字，改顯示符號複習手寫', (tester) async {
    final lesson = kKangxuanPrimerLessons.firstWhere((l) => l.title == '複習一');
    expect(lesson.teachingBlocks.any((b) => b.text.startsWith('生字')), isFalse);
    expect(lesson.content.contains('生字：'), isFalse);
    expect(
      lesson.writingPractice.map((g) => g.char),
      containsAll(['ㄅ', 'ㄆ', 'ㄇ', 'ㄉ', 'ㄧ', 'ㄠ', 'ㄓ', 'ㄗ', 'ㄢ', 'ㄤ']),
    );
    await _pump(tester, LessonDetailScreen(lesson: lesson));
    expect(find.text('生字手寫'), findsNothing);
    expect(find.text('符號複習手寫'), findsOneWidget);
    expect(find.text('再寫前面幾課學過的符號'), findsOneWidget);
  });

  testWidgets('首冊課程可進入生字手寫，一下課程不出現這一步', (tester) async {
    final lesson = kKangxuanPrimerLessons.first;
    await _pump(tester, LessonDetailScreen(lesson: lesson));

    expect(find.text('生字手寫'), findsOneWidget);
    expect(find.text('${lesson.writingPractice.length} 個字'), findsOneWidget);
    expect(find.text('5 題'), findsOneWidget);
    expect(lesson.questions.length, greaterThan(5));

    await tester.ensureVisible(find.text('生字手寫'));
    await tester.tap(find.text('生字手寫'));
    await tester.pumpAndSettle();

    expect(find.text('康康・貓咪'), findsOneWidget);
    expect(lesson.writingPractice.first.char, 'ㄅ');
    expect(find.text('ㄅ'), findsWidgets);
    expect(find.text('爸'), findsOneWidget);
    expect(find.text('下一字'), findsOneWidget);
  });

  testWidgets('進入單元會直接打開預習，第一頁不是整篇課文', (tester) async {
    final lesson = kKangxuanPrimerLessons.first;
    await _pump(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => openLesson(context, lesson),
            child: const Text('進入'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('進入'));
    await tester.pumpAndSettle();

    expect(find.text('預習'), findsWidgets);
    expect(find.text('一次看一點就好。看完按下面的大按鈕繼續。'), findsOneWidget);
    expect(find.textContaining('小花貓在院子裡跑來跑去'), findsNothing);
    expect(find.text('下一步'), findsOneWidget);
  });

  testWidgets('沒有生字的課程不出現手寫步驟', (tester) async {
    final later = kLessons.firstWhere(
      (item) =>
          item.subjectId == 'chinese' &&
          item.grade == 1 &&
          item.semester == Semester.second &&
          item.writingPractice.isEmpty,
    );
    expect(later.writingPractice, isEmpty);
    await _pump(tester, LessonDetailScreen(lesson: later));
    await tester.scrollUntilVisible(find.text('測驗'), 400);
    expect(find.text('測驗'), findsOneWidget);
    expect(find.text('生字手寫'), findsNothing);
  });

  testWidgets('測驗每次從本課題庫抽 5 題，答對後進到下一題', (tester) async {
    final lesson = kKangxuanPrimerLessons.first;
    expect(lesson.questions.length, greaterThan(5));
    await _pump(
      tester,
      QuizScreen(lesson: lesson, random: Random(1)),
    );

    expect(find.text('貓咪（1/5）'), findsOneWidget);
    expect(find.text('第 1 題'), findsOneWidget);

    // 用固定種子可重現抽到的第一題；一年級用 ZhuyinText 顯示。
    final session = sampleLessonQuizQuestions(
      lesson.questions,
      random: Random(1),
    );
    final first = session.first;
    expect(_textOrZhuyin(first.prompt), findsWidgets);

    final answer = first.options[first.correctIndex];
    final answerFinder = find.ancestor(
      of: _quizOption(answer),
      matching: find.byType(InkWell),
    );
    await tester.ensureVisible(answerFinder);
    await tester.tap(answerFinder);
    await tester.pump();
    await tester.tap(find.text('確認答案'));
    await tester.pump();

    expect(_textOrZhuyin(first.explanation!), findsWidgets);
    await tester.tap(find.text('下一題'));
    await tester.pump();
    expect(find.text('第 2 題'), findsOneWidget);
    expect(find.text('貓咪（2/5）'), findsOneWidget);
    expect(_textOrZhuyin(session[1].prompt), findsWidgets);
  });

  testWidgets('手機上的四個選項會拉高，填滿題目下方', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final lesson = kKangxuanPrimerLessons.first;
    final first = sampleLessonQuizQuestions(
      lesson.questions,
      random: Random(1),
    ).first;
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ProgressProvider(),
        child: MaterialApp(
          home: QuizScreen(lesson: lesson, random: Random(1)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final option in first.options) {
      final tile = find.ancestor(
        of: _quizOption(option),
        matching: find.byType(InkWell),
      );
      expect(tester.getSize(tile).height, greaterThan(70));
    }

    await tester.tap(
      find.ancestor(
        of: _quizOption(first.options.first),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('確認答案'));
    await tester.pumpAndSettle();
  });

  testWidgets('開始學習用換頁讀課文', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final lesson = kKangxuanPrimerLessons.first;
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ProgressProvider(),
        child: MaterialApp(home: LessonStudyScreen(lesson: lesson)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PageView), findsOneWidget);
    expect(find.byType(ListView), findsNothing);
    expect(find.text('下一頁'), findsOneWidget);
    expect(find.textContaining('第 1 /'), findsOneWidget);
    expect(find.text('課文'), findsOneWidget);
    expect(_zhuyinContaining('小花貓'), findsWidgets);
    expect(_zhuyinContaining('每個符號念三遍'), findsNothing);
    expect(_zhuyinContaining('先找聲母再找韻母'), findsNothing);

    await tester.tap(find.text('下一頁'));
    await tester.pumpAndSettle();
    expect(find.textContaining('第 2 /'), findsOneWidget);
    expect(find.text('上一頁'), findsOneWidget);
  });

  testWidgets('一年級手寫首頁列出課本生字，並可打開該課', (tester) async {
    await _pump(tester, const HandwritingHubScreen());
    expect(find.text('課本生字'), findsOneWidget);
    expect(find.text('康康・貓咪'), findsOneWidget);
    expect(find.text('阿翰・手拉手'), findsNothing);
    await tester.tap(find.text('康康・貓咪'));
    await tester.pumpAndSettle();
    expect(find.text('下一字'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    final list = find.byType(Scrollable).first;
    await tester.tap(find.text('阿翰'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('阿翰・手拉手'),
      400,
      scrollable: list,
    );
    expect(find.text('阿翰・手拉手'), findsOneWidget);
    await tester.tap(find.text('小南'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('小南・踢踏踢'),
      400,
      scrollable: list,
    );
    expect(find.text('小南・踢踏踢'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('108課綱・小一・學校生活'),
      500,
      scrollable: list,
    );
    expect(find.text('108課綱・小一・學校生活'), findsOneWidget);
    await tester.drag(list, const Offset(0, -2400));
    await tester.pumpAndSettle();
    expect(find.textContaining('108課綱・小二'), findsNothing);
    expect(find.textContaining('108課綱・小四'), findsNothing);
    expect(find.textContaining('108課綱・小六'), findsNothing);
  });
}

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => ProgressProvider(),
      child: MaterialApp(home: home),
    ),
  );
  await tester.pump();
}
