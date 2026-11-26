import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/catalog.dart';
import 'package:kid_learn/curriculum/review/review_question_pool.dart';
import 'package:kid_learn/models/lesson.dart';

void main() {
  test('一到六年級每課題目至少 20 題', () {
    final lessons =
        kLessons.where((lesson) => lesson.grade >= 1 && lesson.grade <= 6);
    expect(lessons, isNotEmpty);
    for (final lesson in lessons) {
      expect(lesson.questions.length, greaterThanOrEqualTo(20),
          reason: lesson.id);
      final prompts = lesson.questions.map((q) => q.prompt).toList();
      expect(prompts.toSet().length, prompts.length, reason: lesson.id);
      final ids = lesson.questions.map((q) => q.id).toList();
      expect(ids.toSet().length, ids.length, reason: lesson.id);
      expect(lesson.objectives.length, greaterThanOrEqualTo(2),
          reason: lesson.id);
      expect(lesson.teachingBlocks, isNotEmpty, reason: lesson.id);
      expect(lesson.summary.contains('之概念與應用'), isFalse, reason: lesson.id);
      expect(lesson.content.contains('重要學習內容'), isFalse, reason: lesson.id);
      expect(lesson.content.contains('重要的生活能力'), isFalse, reason: lesson.id);
      for (final question in lesson.questions) {
        expect(question.prompt.contains('再練'), isFalse, reason: lesson.id);
        expect(question.prompt.contains('再想想'), isFalse, reason: lesson.id);
        expect(question.options, hasLength(4),
            reason: '${lesson.id} ${question.prompt}');
        expect(question.options.toSet(), hasLength(4), reason: question.prompt);
        expect(question.correctIndex, inInclusiveRange(0, 3),
            reason: question.prompt);
        expect(question.explanation, isNotEmpty, reason: question.prompt);
      }
    }

    final withPublisher = lessons.where((lesson) => lesson.publisher != null);
    final subjectsWithPublisher =
        withPublisher.map((lesson) => lesson.subjectId).toSet();
    for (final subject in subjectsWithPublisher) {
      for (var grade = 1; grade <= 6; grade++) {
        final inGrade = lessons
            .where((lesson) =>
                lesson.subjectId == subject && lesson.grade == grade)
            .toList();
        if (!inGrade.any((lesson) => lesson.publisher != null)) continue;
        final visible =
            lessonsForPublisherView(inGrade, TextbookPublisher.kangxuan);
        expect(visible.any((lesson) => lesson.publisher == null), isFalse,
            reason: '$subject-$grade');
      }
    }

    final textbook = lessons.where(
      (lesson) =>
          lesson.publisher != null &&
          (lesson.subjectId == 'chinese' || lesson.subjectId == 'math'),
    );
    for (final lesson in textbook) {
      expect(lesson.questions.length, inInclusiveRange(20, 24),
          reason: lesson.id);
    }
  });

  test('各科各年級延伸題庫至少 20 題', () {
    const subjects = [
      'chinese',
      'math',
      'english',
      'science',
      'social',
      'life'
    ];
    for (final subject in subjects) {
      for (var grade = 1; grade <= 6; grade++) {
        final pool = getReviewPool(subject, grade);
        expect(pool.length, greaterThanOrEqualTo(20),
            reason: '$subject-$grade');
        final prompts = pool.map((q) => q.prompt).toList();
        expect(prompts.toSet().length, prompts.length,
            reason: '$subject-$grade');
        for (final question in pool) {
          expect(question.prompt.contains('再想想'), isFalse,
              reason: '$subject-$grade');
          expect(question.options, hasLength(4), reason: question.prompt);
          expect(question.options.toSet(), hasLength(4),
              reason: question.prompt);
          expect(question.correctIndex, inInclusiveRange(0, 3),
              reason: question.prompt);
          expect(question.explanation, isNotEmpty,
              reason: '$subject-$grade ${question.prompt}');
        }
      }
    }
  });

  test('南一英語三到六年級上下學期都有課', () {
    for (var grade = 3; grade <= 6; grade++) {
      for (final semester in Semester.values) {
        final found = kLessons.where(
          (lesson) =>
              lesson.subjectId == 'english' &&
              lesson.grade == grade &&
              lesson.publisher == TextbookPublisher.nani &&
              lesson.semester == semester,
        );
        expect(found.length, greaterThanOrEqualTo(4),
            reason: 'G$grade ${semester.label}');
      }
    }
  });
}
