import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/catalog.dart';
import 'package:kid_learn/curriculum/math/book10/hanlin_book.dart';
import 'package:kid_learn/curriculum/math/book10/kangxuan_book.dart';
import 'package:kid_learn/curriculum/math/book10/nani_book.dart';
import 'package:kid_learn/curriculum/math/book11/hanlin_book.dart';
import 'package:kid_learn/curriculum/math/book11/kangxuan_book.dart';
import 'package:kid_learn/curriculum/math/book11/nani_book.dart';
import 'package:kid_learn/curriculum/math/book12/hanlin_book.dart';
import 'package:kid_learn/curriculum/math/book12/kangxuan_book.dart';
import 'package:kid_learn/curriculum/math/book12/nani_book.dart';
import 'package:kid_learn/curriculum/math/book9/hanlin_book.dart';
import 'package:kid_learn/curriculum/math/book9/kangxuan_book.dart';
import 'package:kid_learn/curriculum/math/book9/nani_book.dart';
import 'package:kid_learn/models/lesson_block.dart';

void main() {
  test('數學五上到六下三版本單元都齊', () {
    expect(kKangxuanMathBook9Lessons, hasLength(10));
    expect(kHanlinMathBook9Lessons, hasLength(10));
    expect(kNaniMathBook9Lessons, hasLength(10));
    expect(kKangxuanMathBook10Lessons, hasLength(10));
    expect(kHanlinMathBook10Lessons, hasLength(10));
    expect(kNaniMathBook10Lessons, hasLength(10));
    expect(kKangxuanMathBook11Lessons, hasLength(9));
    expect(kHanlinMathBook11Lessons, hasLength(8));
    expect(kNaniMathBook11Lessons, hasLength(8));
    expect(kKangxuanMathBook12Lessons, hasLength(6));
    expect(kHanlinMathBook12Lessons, hasLength(6));
    expect(kNaniMathBook12Lessons, hasLength(6));

    expect(kKangxuanMathBook9Lessons.first.title, '多位小數的加減');
    expect(kKangxuanMathBook9Lessons.last.title, '柱體、錐體和球');
    expect(kHanlinMathBook9Lessons.first.title, '折線圖');
    expect(kHanlinMathBook9Lessons.last.title, '扇形');
    expect(kNaniMathBook9Lessons.first.title, '長條圖和折線圖');
    expect(kNaniMathBook9Lessons.last.title, '正方體和長方體');
    expect(kKangxuanMathBook10Lessons.first.title, '體積');
    expect(kKangxuanMathBook10Lessons.last.title, '生活中的大單位');
    expect(kHanlinMathBook10Lessons.last.title, '線對稱圖形');
    expect(kNaniMathBook10Lessons.last.title, '柱體、錐體和球體');
    expect(kKangxuanMathBook11Lessons.first.title, '最大公因數與最小公倍數');
    expect(kKangxuanMathBook11Lessons.last.title, '放大圖、縮圖與比例尺');
    expect(kHanlinMathBook11Lessons.last.title, '怎樣解題');
    expect(kNaniMathBook11Lessons.last.title, '數量關係');
    expect(kKangxuanMathBook12Lessons.first.title, '小數與分數的計算');
    expect(kKangxuanMathBook12Lessons.last.title, '圓形圖');
    expect(kHanlinMathBook12Lessons.last.title, '角柱與圓柱');
    expect(kNaniMathBook12Lessons.last.title, '柱體的體積和表面積');

    expect(kKangxuanMathBook9Lessons.first.editionLabel, '康軒 · 5上 第 1 單元');
    expect(kNaniMathBook12Lessons.last.editionLabel, '南一 · 6下 第 6 單元');
    expect(kKangxuanMathBook9Lessons.first.id, 'cl-m-5-1-kx-u01');
    expect(kNaniMathBook12Lessons.last.id, 'cl-m-6-2-ny-u06');

    final books = [
      ...kKangxuanMathBook9Lessons,
      ...kHanlinMathBook9Lessons,
      ...kNaniMathBook9Lessons,
      ...kKangxuanMathBook10Lessons,
      ...kHanlinMathBook10Lessons,
      ...kNaniMathBook10Lessons,
      ...kKangxuanMathBook11Lessons,
      ...kHanlinMathBook11Lessons,
      ...kNaniMathBook11Lessons,
      ...kKangxuanMathBook12Lessons,
      ...kHanlinMathBook12Lessons,
      ...kNaniMathBook12Lessons,
    ];
    expect(books.map((l) => l.id).toSet().length, books.length);

    for (final lesson in books) {
      expect(lesson.subjectId, 'math');
      expect(lesson.grade, inInclusiveRange(5, 6));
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

    expect(
      kLessons.where(
        (l) => l.subjectId == 'math' && l.grade == 5 && l.publisher != null,
      ),
      hasLength(60),
    );
    expect(
      kLessons.where(
        (l) => l.subjectId == 'math' && l.grade == 6 && l.publisher != null,
      ),
      hasLength(43),
    );
    expect(
      kLessons.where((l) => l.id.startsWith('ex-ma-5-')).length,
      greaterThan(0),
    );
    expect(
      kLessons.where((l) => l.id.startsWith('ex-ma-6-')).length,
      greaterThan(0),
    );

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
