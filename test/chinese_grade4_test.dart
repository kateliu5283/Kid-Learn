import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/catalog.dart';
import 'package:kid_learn/curriculum/chinese/book7/hanlin_book.dart';
import 'package:kid_learn/curriculum/chinese/book7/kangxuan_book.dart';
import 'package:kid_learn/curriculum/chinese/book7/nani_book.dart';
import 'package:kid_learn/curriculum/chinese/book8/hanlin_book.dart';
import 'package:kid_learn/curriculum/chinese/book8/kangxuan_book.dart';
import 'package:kid_learn/curriculum/chinese/book8/nani_book.dart';
import 'package:kid_learn/curriculum/handwriting/lesson_writing.dart';
import 'package:kid_learn/models/lesson.dart';

void main() {
  test('國語四上四下三版本十二課都齊', () {
    expect(kKangxuanBook7Lessons, hasLength(12));
    expect(kHanlinBook7Lessons, hasLength(12));
    expect(kNaniBook7Lessons, hasLength(12));
    expect(kKangxuanBook8Lessons, hasLength(12));
    expect(kHanlinBook8Lessons, hasLength(12));
    expect(kNaniBook8Lessons, hasLength(12));

    expect(kKangxuanBook7Lessons.first.title, '水陸小高手');
    expect(kKangxuanBook8Lessons.last.title, '如來佛的手掌心');
    expect(kHanlinBook7Lessons.first.title, '美麗島');
    expect(kHanlinBook8Lessons.last.title, '閱讀課');
    expect(kNaniBook7Lessons.first.title, '窗口邊的臺灣欒樹');
    expect(kNaniBook8Lessons.last.title, '九蛙傳奇');
    expect(kKangxuanBook7Lessons.first.editionLabel, '康康 · 4上 第七冊 第 1 課');
    expect(kNaniBook8Lessons.last.editionLabel, '小南 · 4下 第八冊 第 12 課');
    expect(kKangxuanBook7Lessons.first.id, 'cl-c-4-1-kx-v7-01');
    expect(kNaniBook8Lessons.last.id, 'cl-c-4-2-ny-v8-12');

    final books = [
      ...kKangxuanBook7Lessons,
      ...kHanlinBook7Lessons,
      ...kNaniBook7Lessons,
      ...kKangxuanBook8Lessons,
      ...kHanlinBook8Lessons,
      ...kNaniBook8Lessons,
    ];
    expect(books.map((l) => l.id).toSet().length, books.length);

    for (final lesson in books) {
      expect(lesson.grade, 4, reason: lesson.id);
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
      final meanings = <String>{};
      for (final glyph in lesson.writingPractice) {
        expect(passage.contains(glyph.char), isTrue,
            reason: '${lesson.title} ${glyph.char}');
        expect(glyph.strokes, greaterThan(0));
        expect(glyph.zhuyin, isNotEmpty);
        expect(meanings.add(glyph.meaning), isTrue,
            reason: '${lesson.title} ${glyph.char}');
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
      (l) => l.subjectId == 'chinese' && l.grade == 4 && l.publisher != null,
    );
    expect(publisher.length, 72);

    final core = kLessons.where((l) => l.id == 'cl-c-4-1-u1').toList();
    expect(core, hasLength(1));
    expect(core.single.publisher, isNull);

    final allIds = kLessons.map((l) => l.id).toList();
    expect(allIds.toSet().length, allIds.length);
  });
}
