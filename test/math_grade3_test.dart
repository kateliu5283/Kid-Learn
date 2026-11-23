import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/catalog.dart';
import 'package:kid_learn/curriculum/math/book5/hanlin_book.dart';
import 'package:kid_learn/curriculum/math/book5/kangxuan_book.dart';
import 'package:kid_learn/curriculum/math/book5/nani_book.dart';
import 'package:kid_learn/curriculum/math/book6/hanlin_book.dart';
import 'package:kid_learn/curriculum/math/book6/kangxuan_book.dart';
import 'package:kid_learn/curriculum/math/book6/nani_book.dart';
import 'package:kid_learn/models/lesson.dart';
import 'package:kid_learn/models/lesson_block.dart';

void main() {
  test('數學三上三下三版本單元都齊', () {
    expect(kKangxuanMathBook5Lessons, hasLength(9));
    expect(kHanlinMathBook5Lessons, hasLength(9));
    expect(kNaniMathBook5Lessons, hasLength(9));
    expect(kKangxuanMathBook6Lessons, hasLength(9));
    expect(kHanlinMathBook6Lessons, hasLength(9));
    expect(kNaniMathBook6Lessons, hasLength(10));

    expect(kKangxuanMathBook5Lessons.first.title, '10000 以內的數');
    expect(kKangxuanMathBook5Lessons.first.editionLabel, '康軒 · 3上 第 1 單元');
    expect(kHanlinMathBook5Lessons.last.title, '列表與規律');
    expect(kNaniMathBook6Lessons.last.title, '報讀表格');
    expect(kNaniMathBook6Lessons.last.editionLabel, '南一 · 3下 第 10 單元');
    expect(kKangxuanMathBook5Lessons.first.id, 'cl-m-3-1-kx-u01');
    expect(kNaniMathBook6Lessons.last.id, 'cl-m-3-2-ny-u10');

    final books = [
      ...kKangxuanMathBook5Lessons,
      ...kHanlinMathBook5Lessons,
      ...kNaniMathBook5Lessons,
      ...kKangxuanMathBook6Lessons,
      ...kHanlinMathBook6Lessons,
      ...kNaniMathBook6Lessons,
    ];
    expect(books.map((l) => l.id).toSet().length, books.length);

    for (final lesson in books) {
      expect(lesson.subjectId, 'math');
      expect(lesson.grade, 3);
      expect(lesson.publisher, isNotNull);
      expect(lesson.unit, inInclusiveRange(1, 10));
      expect(lesson.questions.length, inInclusiveRange(20, 24),
          reason: lesson.id);
      expect(
        lesson.questions.where((q) => q.id.contains('-bank-')).length,
        greaterThanOrEqualTo(12),
        reason: lesson.id,
      );
      expect(lesson.objectives.length, greaterThanOrEqualTo(2));
      expect(lesson.keyPoints.length, greaterThanOrEqualTo(2));
      expect(lesson.vocabulary.length, greaterThanOrEqualTo(2));
      for (final vocab in lesson.vocabulary) {
        expect(vocab.example, contains(vocab.term), reason: lesson.id);
      }
      expect(lesson.teachingBlocks, isNotEmpty);
      expect(
        lesson.teachingBlocks.map((b) => b.kind).toSet(),
        containsAll([
          LessonBlockKind.intro,
          LessonBlockKind.example,
          LessonBlockKind.step,
          LessonBlockKind.tip,
        ]),
        reason: lesson.id,
      );
      final prompts = lesson.questions.map((q) => q.prompt).toList();
      expect(prompts.toSet().length, prompts.length, reason: lesson.id);
      for (final q in lesson.questions) {
        expect(q.options.length, 4, reason: q.prompt);
        expect(q.options.toSet().length, 4, reason: q.prompt);
        expect(q.correctIndex, inInclusiveRange(0, 3));
        expect(q.explanation, isNotNull);
        _checkEquation(q.prompt, q.options[q.correctIndex]);
      }
    }

    final publisher = kLessons.where(
      (l) => l.subjectId == 'math' && l.grade == 3 && l.publisher != null,
    );
    expect(publisher.length, 55);

    final allIds = kLessons.map((l) => l.id).toList();
    expect(allIds.toSet().length, allIds.length);
  });
}

void _checkEquation(String prompt, String answer) {
  final add = RegExp(r'^(\d+) \+ (\d+) = \?$').firstMatch(prompt);
  if (add != null) {
    final expectSum = int.parse(add.group(1)!) + int.parse(add.group(2)!);
    expect(answer, '$expectSum', reason: prompt);
  }
  final sub = RegExp(r'^(\d+) - (\d+) = \?$').firstMatch(prompt);
  if (sub != null) {
    final a = int.parse(sub.group(1)!);
    final b = int.parse(sub.group(2)!);
    expect(a >= b, isTrue, reason: prompt);
    expect(answer, '${a - b}', reason: prompt);
  }
  final mul = RegExp(r'^(\d+) × (\d+) = \?$').firstMatch(prompt);
  if (mul != null) {
    final expectProduct = int.parse(mul.group(1)!) * int.parse(mul.group(2)!);
    expect(answer, '$expectProduct', reason: prompt);
  }
}
