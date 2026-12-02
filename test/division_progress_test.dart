import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/catalog.dart';
import 'package:kid_learn/curriculum/math/division_progress.dart';
import 'package:kid_learn/curriculum/review/review_question_pool.dart';
import 'package:kid_learn/models/lesson.dart';
import 'package:kid_learn/providers/parent_auth_provider.dart';
import 'package:kid_learn/providers/progress_provider.dart';
import 'package:kid_learn/screens/lesson/review_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Lesson grade2(TextbookPublisher publisher, String title) {
    return kLessons.firstWhere(
      (lesson) =>
          lesson.subjectId == 'math' &&
          lesson.grade == 2 &&
          lesson.publisher == publisher &&
          lesson.title == title,
    );
  }

  bool Function(String) studiedOnly(String id) =>
      (lessonId) => lessonId == id;

  test('二年級延伸題裡有除法，但進度沒到就不能算學過', () {
    final pool = getReviewPool('math', 2);
    expect(pool.any((q) => promptUsesDivision(q.prompt)), isTrue);

    expect(
      hasReachedDivision(
        lessons: kLessons,
        grade: 2,
        hasStudied: (_) => false,
      ),
      isFalse,
    );
    expect(
      hasReachedDivision(
        lessons: kLessons,
        grade: 2,
        hasStudied: studiedOnly(grade2(TextbookPublisher.kangxuan, '1000 以內的數').id),
      ),
      isFalse,
    );
    expect(
      hasReachedDivision(
        lessons: kLessons,
        grade: 2,
        hasStudied: studiedOnly(
          kLessons
              .firstWhere(
                (lesson) =>
                    lesson.publisher == TextbookPublisher.nani &&
                    lesson.grade == 2 &&
                    lesson.semester == Semester.second &&
                    lesson.unit == 1,
              )
              .id,
        ),
      ),
      isFalse,
    );
  });

  test('各版本要走到自己的平分課，除法才會開放', () {
    expect(
      hasReachedDivision(
        lessons: kLessons,
        grade: 2,
        hasStudied: studiedOnly(grade2(TextbookPublisher.kangxuan, '分分看').id),
      ),
      isTrue,
    );
    expect(
      hasReachedDivision(
        lessons: kLessons,
        grade: 2,
        hasStudied: studiedOnly(grade2(TextbookPublisher.nani, '分東西').id),
      ),
      isTrue,
    );
    expect(
      hasReachedDivision(
        lessons: kLessons,
        grade: 2,
        hasStudied: studiedOnly(grade2(TextbookPublisher.hanlin, '分裝與平分').id),
      ),
      isTrue,
    );

    final later = grade2(TextbookPublisher.kangxuan, '分數');
    expect(
      hasReachedDivision(
        lessons: kLessons,
        grade: 2,
        hasStudied: studiedOnly(later.id),
      ),
      isTrue,
    );

    final pool = getReviewPool('math', 2);
    final locked = gateDivisionQuestions(pool, allowDivision: false);
    expect(pool.any((q) => promptUsesDivision(q.prompt)), isTrue);
    expect(locked.any((q) => promptUsesDivision(q.prompt)), isFalse);
    expect(
      gateDivisionQuestions(pool, allowDivision: true).length,
      pool.length,
    );
  });

  testWidgets('二年級數學綜合複習在平分課之前不出除法', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final progress = ProgressProvider();
    await progress.load();
    await progress.addProfile(name: '小明', grade: 2, avatar: '🦊');
    await progress.setLessonResult(
      lessonId: grade2(TextbookPublisher.kangxuan, '1000 以內的數').id,
      score: 4,
      total: 4,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: progress),
          ChangeNotifierProvider(create: (_) => ParentAuthProvider()),
        ],
        child: const MaterialApp(
          home: ReviewScreen(subjectId: 'math', grade: 2),
        ),
      ),
    );
    await tester.pump();

    for (var i = 0; i < 10; i++) {
      final prompt = tester.widget<Text>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              widget.style?.fontSize == 18 &&
              widget.style?.fontWeight == FontWeight.w700,
        ),
      );
      expect(
        promptUsesDivision(prompt.data ?? ''),
        isFalse,
        reason: prompt.data,
      );
      if (i == 9) break;
      await tester.tap(find.text('A'));
      await tester.pump();
      await tester.tap(find.text('下一題'));
      await tester.pump();
    }
  });
}
