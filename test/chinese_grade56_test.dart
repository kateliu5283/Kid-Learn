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

    final grade5Unit1 = [
      kKangxuanBook9Lessons.first,
      kHanlinBook9Lessons.first,
      kNaniBook9Lessons.first,
      kKangxuanBook10Lessons.first,
      kHanlinBook10Lessons.first,
      kNaniBook10Lessons.first,
    ];
    final unit1Passages = grade5Unit1
        .map((lesson) => lesson.content.split('生字：').first)
        .toList();
    expect(unit1Passages.toSet().length, grade5Unit1.length);
    expect(
      unit1Passages.where((passage) => passage.contains('短文裡有')).length,
      0,
    );
    expect(
      kKangxuanBook9Lessons.first.writingPractice.map((g) => g.char).join(),
      isNot(
        kHanlinBook9Lessons.first.writingPractice.map((g) => g.char).join(),
      ),
    );
    expect(
      kHanlinBook9Lessons.first.writingPractice.map((g) => g.char).join(),
      isNot(kNaniBook9Lessons.first.writingPractice.map((g) => g.char).join()),
    );

    expect(kKangxuanBook9Lessons.first.editionLabel, '康康 · 5上 第九冊 第 1 課');
    expect(kNaniBook12Lessons.last.editionLabel, '小南 · 6下 第十二冊 第 9 課');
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
      final zhuyinCount = prompts
          .where((prompt) =>
              prompt.contains('注音') ||
              prompt.contains('聲調') ||
              prompt.contains('念「'))
          .length;
      expect(zhuyinCount, 0, reason: lesson.id);
      expect(prompts.where((prompt) => prompt.contains('有幾畫')), isEmpty,
          reason: lesson.id);
      expect(prompts, isNot(contains('短文說今天讀的故事叫什麼？')),
          reason: lesson.id);
      expect(
        prompts.where((prompt) => prompt.contains('意思')).length,
        greaterThanOrEqualTo(8),
        reason: lesson.id,
      );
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
      final seen = <String>{};
      for (final rune in lesson.title.runes) {
        final ch = String.fromCharCode(rune);
        final code = ch.codeUnitAt(0);
        if (code < 0x4E00 || code > 0x9FFF || !seen.add(ch)) continue;
        expect(
          lesson.writingPractice.map((g) => g.char),
          contains(ch),
          reason: '${lesson.id} 缺課名用字 $ch',
        );
      }
    }

    final mosquito = kKangxuanBook9Lessons.first;
    expect(
      mosquito.writingPractice.map((g) => g.char).take(4).toList(),
      ['蚊', '帳', '大', '使'],
    );
    final between = kHanlinBook9Lessons.first;
    expect(
      between.writingPractice.map((g) => g.char),
      containsAll(['你', '我', '之', '間']),
    );
    expect(
      mosquito.writingPractice.map((g) => g.char).toSet(),
      isNot(equals(between.writingPractice.map((g) => g.char).toSet())),
    );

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

    final shared = <String, List<String>>{};
    for (final lesson in kLessons.where(
      (item) => item.subjectId == 'chinese' && item.publisher != null,
    )) {
      final body = lesson.content
          .split('生字：')
          .first
          .replaceAll(lesson.title, '〈課名〉')
          .replaceAll(RegExp(r'\s+'), '');
      final key = '${lesson.grade}|${lesson.semester}|${lesson.unit}|$body';
      shared.putIfAbsent(key, () => []).add('${lesson.publisher!.label} ${lesson.title}');
    }
    final clashes = shared.entries.where((entry) => entry.value.length > 1);
    expect(clashes, isEmpty, reason: clashes.map((e) => e.value.join(' / ')).join('\n'));
  });
}
