import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/lesson_quiz_session.dart';
import 'package:kid_learn/models/question.dart';

Question _q(String id) => Question(
      id: id,
      type: QuestionType.multipleChoice,
      prompt: id,
      options: const ['A', 'B', 'C', 'D'],
      correctIndex: 0,
      explanation: 'ok',
    );

void main() {
  test('題庫足夠時每次固定抽 5 題', () {
    final bank = [for (var i = 0; i < 20; i++) _q('q$i')];
    final session = sampleLessonQuizQuestions(bank, random: Random(1));
    expect(session, hasLength(kLessonQuizSessionSize));
    expect(session.map((q) => q.id).toSet(), hasLength(5));
    for (final question in session) {
      expect(bank.map((q) => q.id), contains(question.id));
    }
  });

  test('題庫不足 5 題時全出', () {
    final bank = [_q('a'), _q('b'), _q('c')];
    final session = sampleLessonQuizQuestions(bank, random: Random(2));
    expect(session, hasLength(3));
    expect(session.map((q) => q.id).toSet(), {'a', 'b', 'c'});
    expect(lessonQuizSessionSize(3), 3);
    expect(lessonQuizSessionSize(0), 0);
    expect(lessonQuizSessionSize(20), 5);
  });

  test('同一題庫不同種子可以抽到不同組合', () {
    final bank = [for (var i = 0; i < 20; i++) _q('q$i')];
    final a = sampleLessonQuizQuestions(bank, random: Random(1))
        .map((q) => q.id)
        .join(',');
    final b = sampleLessonQuizQuestions(bank, random: Random(99))
        .map((q) => q.id)
        .join(',');
    expect(a, isNot(equals(b)));
  });

  test('完成條件以 session 題數為準，不是整庫', () {
    final bank = [for (var i = 0; i < 20; i++) _q('q$i')];
    final session = sampleLessonQuizQuestions(bank, random: Random(3));
    expect(bank.length, 20);
    expect(session.length, 5);
    expect(session.length, isNot(equals(bank.length)));
  });
}
