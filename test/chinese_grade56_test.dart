import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/catalog.dart';
import 'package:kid_learn/curriculum/chinese/book10/hanlin_book.dart';
import 'package:kid_learn/curriculum/chinese/book10/kangxuan_book.dart';
import 'package:kid_learn/curriculum/chinese/book10/nani_book.dart';
import 'package:kid_learn/curriculum/chinese/book11/hanlin_book.dart';
import 'package:kid_learn/curriculum/chinese/book11/kangxuan_book.dart';
import 'package:kid_learn/curriculum/chinese/book11/nani_book.dart';
import 'package:kid_learn/curriculum/chinese/book12/hanlin_book.dart';
import 'package:kid_learn/curriculum/chinese/book12/kangxuan_book.dart';
import 'package:kid_learn/curriculum/chinese/book12/nani_book.dart';
import 'package:kid_learn/curriculum/chinese/book9/hanlin_book.dart';
import 'package:kid_learn/curriculum/chinese/book9/kangxuan_book.dart';
import 'package:kid_learn/curriculum/chinese/book9/nani_book.dart';
import 'package:kid_learn/curriculum/handwriting/lesson_writing.dart';

void main() {
  test('國語五上到六下三版本課文都齊', () {
    expect(kKangxuanBook9Lessons, hasLength(12));
    expect(kHanlinBook9Lessons, hasLength(12));
    expect(kNaniBook9Lessons, hasLength(12));
    expect(kKangxuanBook10Lessons, hasLength(12));
    expect(kHanlinBook10Lessons, hasLength(12));
    expect(kNaniBook10Lessons, hasLength(12));
    expect(kKangxuanBook11Lessons, hasLength(12));
    expect(kHanlinBook11Lessons, hasLength(12));
    expect(kNaniBook11Lessons, hasLength(12));
    expect(kKangxuanBook12Lessons, hasLength(9));
    expect(kHanlinBook12Lessons, hasLength(9));
    expect(kNaniBook12Lessons, hasLength(9));

    expect(kKangxuanBook9Lessons.first.title, '蚊帳大使');
    expect(kKangxuanBook9Lessons.last.title, '荒島上的國王');
    expect(kHanlinBook9Lessons.first.title, '你我之間');
    expect(kHanlinBook9Lessons.last.title, '藍色連身裙');
    expect(kNaniBook9Lessons.first.title, '幸福筆記本');
    expect(kNaniBook9Lessons.last.title, '漫遊詩情');
    expect(kKangxuanBook10Lessons.first.title, '你會怎麼回答');
    expect(kKangxuanBook10Lessons.last.title, '神農嘗百草');
    expect(kHanlinBook10Lessons.last.title, '三個問題');
    expect(kNaniBook10Lessons.last.title, '金字塔之謎');
    expect(kKangxuanBook11Lessons.first.title, '跑道');
    expect(kKangxuanBook11Lessons.last.title, '祕密花園');
    expect(kHanlinBook11Lessons.last.title, '存根');
    expect(kNaniBook11Lessons.last.title, '少年筆耕');
    expect(kKangxuanBook12Lessons.first.title, '馬達加斯加，出發！');
    expect(kKangxuanBook12Lessons.last.title, '成為人生的開拓者');
    expect(kHanlinBook12Lessons.last.title, '雛鳥試飛');
    expect(kNaniBook12Lessons.last.title, '每一個孩子都有一條自己的小路');

    expect(kKangxuanBook9Lessons.first.editionLabel, '康軒 · 5上 第九冊 第 1 課');
    expect(kNaniBook12Lessons.last.editionLabel, '南一 · 6下 第十二冊 第 9 課');
    expect(kKangxuanBook9Lessons.first.id, 'cl-c-5-1-kx-v9-01');
    expect(kNaniBook12Lessons.last.id, 'cl-c-6-2-ny-v12-09');

    final books = [
      ...kKangxuanBook9Lessons,
      ...kHanlinBook9Lessons,
      ...kNaniBook9Lessons,
      ...kKangxuanBook10Lessons,
      ...kHanlinBook10Lessons,
      ...kNaniBook10Lessons,
      ...kKangxuanBook11Lessons,
      ...kHanlinBook11Lessons,
      ...kNaniBook11Lessons,
      ...kKangxuanBook12Lessons,
      ...kHanlinBook12Lessons,
      ...kNaniBook12Lessons,
    ];
    expect(books.map((l) => l.id).toSet().length, books.length);

    for (final lesson in books) {
      expect(lesson.grade, inInclusiveRange(5, 6), reason: lesson.id);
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

    expect(
      kLessons.where(
        (l) => l.subjectId == 'chinese' && l.grade == 5 && l.publisher != null,
      ),
      hasLength(72),
    );
    expect(
      kLessons.where(
        (l) => l.subjectId == 'chinese' && l.grade == 6 && l.publisher != null,
      ),
      hasLength(63),
    );
    expect(kLessons.where((l) => l.id == 'ex-cn-5-1-1'), hasLength(1));
    expect(kLessons.where((l) => l.id == 'ex-cn-6-2-1'), isNotEmpty);

    final allIds = kLessons.map((l) => l.id).toList();
    expect(allIds.toSet().length, allIds.length);
  });
}
