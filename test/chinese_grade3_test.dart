import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/catalog.dart';
import 'package:kid_learn/curriculum/chinese/book5/hanlin_book.dart';
import 'package:kid_learn/curriculum/chinese/book5/kangxuan_book.dart';
import 'package:kid_learn/curriculum/chinese/book5/nani_book.dart';
import 'package:kid_learn/curriculum/chinese/book6/hanlin_book.dart';
import 'package:kid_learn/curriculum/chinese/book6/kangxuan_book.dart';
import 'package:kid_learn/curriculum/chinese/book6/nani_book.dart';
import 'package:kid_learn/curriculum/handwriting/lesson_writing.dart';
import 'package:kid_learn/models/lesson.dart';

void main() {
  test('國語三上三下三版本十二課都齊', () {
    expect(kKangxuanBook5Lessons, hasLength(12));
    expect(kHanlinBook5Lessons, hasLength(12));
    expect(kNaniBook5Lessons, hasLength(12));
    expect(kKangxuanBook6Lessons, hasLength(12));
    expect(kHanlinBook6Lessons, hasLength(12));
    expect(kNaniBook6Lessons, hasLength(12));

    expect(kKangxuanBook5Lessons.first.title, '心的悄悄話');
    expect(kKangxuanBook6Lessons.last.title, '還要跌幾次');
    expect(kHanlinBook5Lessons.first.title, '時間是什麼');
    expect(kHanlinBook6Lessons.last.title, '掉進一個兔子洞');
    expect(kNaniBook5Lessons.first.title, '你好，新朋友');
    expect(kNaniBook6Lessons.last.title, '騎樓');
    expect(kKangxuanBook5Lessons.first.editionLabel, '康軒 · 3上 第五冊 第 1 課');
    expect(kNaniBook6Lessons.last.editionLabel, '南一 · 3下 第六冊 第 12 課');
    expect(kKangxuanBook5Lessons.first.id, 'cl-c-3-1-kx-v5-01');
    expect(kNaniBook6Lessons.last.id, 'cl-c-3-2-ny-v6-12');

    final books = [
      ...kKangxuanBook5Lessons,
      ...kHanlinBook5Lessons,
      ...kNaniBook5Lessons,
      ...kKangxuanBook6Lessons,
      ...kHanlinBook6Lessons,
      ...kNaniBook6Lessons,
    ];
    expect(books.map((l) => l.id).toSet().length, books.length);

    for (final lesson in books) {
      expect(lesson.grade, 3, reason: lesson.id);
      expect(lesson.subjectId, 'chinese');
      expect(lesson.part, isNotNull);
      expect(lesson.questions.length, inInclusiveRange(20, 24),
          reason: lesson.id);
      expect(lesson.writingPractice.length, greaterThanOrEqualTo(8),
          reason: lesson.title);
      expect(lesson.objectives, isNotEmpty);
      expect(lesson.keyPoints, isNotEmpty);
      expect(lesson.vocabulary.length, greaterThanOrEqualTo(3));
      final passage = lesson.content.split('生字：').first;
      for (final glyph in lesson.writingPractice) {
        expect(passage.contains(glyph.char), isTrue,
            reason: '${lesson.title} ${glyph.char}');
        expect(glyph.strokes, greaterThan(0));
        expect(glyph.zhuyin, isNotEmpty);
      }
      expect(
        lesson.content.contains(
          '生字：${lesson.writingPractice.map((g) => g.char).join('、')}',
        ),
        isTrue,
        reason: lesson.id,
      );
      final prompts = lesson.questions.map((q) => q.prompt).toList();
      expect(prompts.toSet().length, prompts.length, reason: lesson.id);
      for (final q in lesson.questions) {
        expect(q.options.length, 4, reason: q.prompt);
        expect(q.options.toSet().length, 4, reason: q.prompt);
        expect(q.correctIndex, inInclusiveRange(0, 3));
        expect(q.explanation, isNotNull);
      }
      for (final vocab in lesson.vocabulary) {
        expect(vocab.example, contains(vocab.term), reason: lesson.id);
      }
      expect(writingSetFor(lesson), isNotNull);
    }

    final publisher = kLessons.where(
      (l) => l.subjectId == 'chinese' && l.grade == 3 && l.publisher != null,
    );
    expect(publisher.length, 72);

    final core = kLessons.where((l) => l.id == 'cl-c-3-1-u1').toList();
    expect(core, hasLength(1));
    expect(core.single.publisher, isNull);

    final allIds = kLessons.map((l) => l.id).toList();
    expect(allIds.toSet().length, allIds.length);
  });
}
