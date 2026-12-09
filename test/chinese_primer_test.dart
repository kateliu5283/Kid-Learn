import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/catalog.dart';
import 'package:kid_learn/curriculum/chinese/primer/hanlin_primer.dart';
import 'package:kid_learn/curriculum/chinese/primer/kangxuan_primer.dart';
import 'package:kid_learn/curriculum/chinese/primer/nani_primer.dart';
import 'package:kid_learn/curriculum/chinese/primer/primer_builder.dart';
import 'package:kid_learn/curriculum/handwriting/lesson_writing.dart';
import 'package:kid_learn/curriculum/handwriting/stroke_templates.dart';
import 'package:kid_learn/models/lesson.dart';
import 'package:kid_learn/models/lesson_block.dart';


void main() {
  test('國語首冊三版本課次、練習與測驗都齊', () {
    expect(kKangxuanPrimerLessons.map((l) => l.title).toList(), [
      '貓咪',
      '鵝寶寶',
      '河馬和河狸',
      '複習一',
      '笑嘻嘻',
      '翹翹板',
      '謝謝老師',
      '複習二',
      '龜兔賽跑',
      '拔蘿蔔',
      '動物狂歡會',
      '複習三',
    ]);
    expect(kHanlinPrimerLessons.map((l) => l.title).toList(), [
      '手拉手',
      '排一排',
      '來數數',
      '找一找',
      '統整活動一',
      '雨來了',
      '山坡上的學校',
      '值日生',
      '運動會',
      '做卡片',
      '統整活動二',
    ]);
    expect(kNaniPrimerLessons.map((l) => l.title).toList(), [
      '踢踏踢',
      '木馬',
      '晚安',
      '統整活動一',
      '紙飛機',
      '好漂亮',
      '剪刀石頭布',
      '統整活動二',
      '不來梅樂隊',
      '小蝌蚪找媽媽',
      '動物狂歡節',
      '統整活動三',
    ]);

    final primer = [
      ...kKangxuanPrimerLessons,
      ...kHanlinPrimerLessons,
      ...kNaniPrimerLessons,
    ];
    final ids = primer.map((l) => l.id).toSet();
    expect(ids.length, primer.length);

    for (final lesson in primer) {
      expect(lesson.subjectId, 'chinese');
      expect(lesson.grade, 1);
      expect(lesson.semester, Semester.first);
      expect(lesson.publisher, isNotNull);
      expect(lesson.questions.length, greaterThanOrEqualTo(20));
      expect(lesson.writingPractice.length, greaterThanOrEqualTo(4));
      expect(lesson.vocabulary, isNotEmpty);
      final prompts = lesson.questions.map((q) => q.prompt).toList();
      expect(prompts.toSet().length, prompts.length, reason: lesson.id);
      expect(lesson.objectives, isNotEmpty);
      if (isPrimerReviewLesson(lesson)) {
        expect(lesson.content.contains('複習符號'), isTrue, reason: lesson.id);
        expect(lesson.content.contains('本課符號'), isFalse, reason: lesson.id);
        expect(lesson.content.contains('生字：'), isFalse, reason: lesson.id);
        expect(
          lesson.teachingBlocks.any((b) => b.text.startsWith('匯總練習')),
          isTrue,
          reason: lesson.id,
        );
      } else {
        expect(lesson.content.contains('本課符號'), isTrue, reason: lesson.id);
      }
      for (final q in lesson.questions) {
        expect(q.options.length, 4, reason: '${lesson.id} ${q.id}');
        expect(q.options.toSet().length, 4, reason: q.prompt);
        expect(q.correctIndex, inInclusiveRange(0, 3), reason: q.id);
        expect(q.explanation, isNotNull);
      }
      for (final glyph in lesson.writingPractice) {
        expect(
          RegExp(r'^[ㄅ-ㄩ]+$').hasMatch(glyph.char),
          isTrue,
          reason: '${lesson.id} ${glyph.char}',
        );
        expect(glyph.strokes, greaterThan(0));
        expect(glyph.zhuyin, isNotEmpty);
        expect(glyph.meaning, contains('例字'));
      }
    }

    expect(
      kKangxuanPrimerLessons.first.writingPractice.map((g) => g.char).toList(),
      ['ㄅ', 'ㄆ', 'ㄇ', 'ㄉ', 'ㄧ', 'ㄠ'],
    );

    final seeSaw = kKangxuanPrimerLessons.firstWhere((l) => l.title == '翹翹板');
    expect(seeSaw.summary, contains('ㄧㄚ、ㄧㄡ、ㄧㄤ'));
    expect(seeSaw.summary, isNot(contains(RegExp(r'ㄧ\s+ㄚ'))));
    expect(
      seeSaw.summary,
      startsWith('認識 ㄋ、ㄍ、ㄞ、ㄥ、ㄧㄚ、ㄧㄡ、ㄧㄤ'),
    );

    final review1 = kKangxuanPrimerLessons.firstWhere((l) => l.title == '複習一');
    expect(isPrimerReviewLesson(review1), isTrue);
    expect(
      review1.teachingBlocks.any((b) => b.text.startsWith('生字')),
      isFalse,
      reason: '複習一不應有獨立生字區塊',
    );
    expect(
      review1.teachingBlocks
          .where((b) => b.kind == LessonBlockKind.phonics)
          .map((b) => b.leading)
          .toList(),
      containsAll(['ㄅ', 'ㄆ', 'ㄇ', 'ㄉ', 'ㄧ', 'ㄠ', 'ㄓ', 'ㄗ', 'ㄢ', 'ㄤ']),
    );
    // 手寫＝前三課符號匯總，不是新的本課生字
    final prevSymbols = <String>{
      for (final lesson in kKangxuanPrimerLessons.take(3))
        for (final block in lesson.teachingBlocks)
          if (block.kind == LessonBlockKind.phonics && block.leading != null)
            block.leading!,
    };
    expect(
      review1.writingPractice.map((g) => g.char).toSet(),
      prevSymbols,
    );
    final reviewSet = writingSetFor(review1)!;
    expect(reviewSet.description, contains('複習符號'));
    expect(reviewSet.description, isNot(contains('個生字')));

    final g1s1 = kLessons.where(
      (l) => l.subjectId == 'chinese' && l.grade == 1 && l.semester == Semester.first,
    );
    expect(g1s1.every((l) => l.publisher != null), isTrue);
    expect(g1s1.any((l) => l.title == '上學了'), isFalse);
  });

  test('每題正確答案都和注音、聲調、例句一致', () {
    final primer = [
      ...kKangxuanPrimerLessons,
      ...kHanlinPrimerLessons,
      ...kNaniPrimerLessons,
    ];
    for (final lesson in primer) {
      expect(lesson.questions.length, inInclusiveRange(20, 24), reason: lesson.id);
      for (final q in lesson.questions) {
        final answer = q.options[q.correctIndex];
        final explanation = q.explanation ?? '';
        final checked = _checkQuestion(q.prompt, answer, explanation, q.options);
        if (q.id.contains('-bank-')) {
          expect(checked, isTrue, reason: '${lesson.id} ${q.prompt}');
        }
      }
    }
  });

  test('首冊生字是注音符號，筆畫符合教育部注音手冊，並能轉成手寫字庫', () {
    const moe = {
      'ㄅ': 1, 'ㄆ': 2, 'ㄇ': 2, 'ㄈ': 2, 'ㄉ': 2, 'ㄊ': 3, 'ㄋ': 1, 'ㄌ': 2,
      'ㄍ': 2, 'ㄎ': 2, 'ㄏ': 2, 'ㄐ': 2, 'ㄑ': 1, 'ㄒ': 2, 'ㄓ': 4, 'ㄔ': 3,
      'ㄕ': 3, 'ㄖ': 4, 'ㄗ': 2, 'ㄘ': 2, 'ㄙ': 2, 'ㄚ': 3, 'ㄛ': 2, 'ㄜ': 2,
      'ㄝ': 3, 'ㄞ': 3, 'ㄟ': 1, 'ㄠ': 3, 'ㄡ': 2, 'ㄢ': 2, 'ㄣ': 1, 'ㄤ': 3,
      'ㄥ': 1, 'ㄦ': 2, 'ㄧ': 1, 'ㄨ': 2, 'ㄩ': 2,
    };

    int strokesOf(String symbol) => symbol.runes
        .map((r) => moe[String.fromCharCode(r)]!)
        .fold(0, (a, b) => a + b);

    final primer = [
      ...kKangxuanPrimerLessons,
      ...kHanlinPrimerLessons,
      ...kNaniPrimerLessons,
    ];
    for (final lesson in primer) {
      final chars = lesson.writingPractice.map((g) => g.char).toList();
      expect(chars.toSet().length, chars.length, reason: lesson.id);
      if (isPrimerReviewLesson(lesson)) {
        expect(lesson.content.contains('生字：'), isFalse, reason: lesson.id);
      } else {
        expect(lesson.content.contains('生字：${chars.join('、')}'), isTrue);
        expect(
          lesson.content,
          isNot(contains(RegExp(r'生字：[爸跑咪大衣貓]'))),
          reason: lesson.id,
        );
      }
      for (final glyph in lesson.writingPractice) {
        expect(glyph.strokes, strokesOf(glyph.char), reason: glyph.char);
        expect(glyph.zhuyin, isNot(contains(' ')));
        expect(RegExp(r'[\u4e00-\u9fff]').hasMatch(glyph.zhuyin), isTrue,
            reason: '${glyph.char} 應附例字');
      }
      final set = writingSetFor(lesson);
      expect(set, isNotNull);
      expect(set!.id, 'hw-${lesson.id}');
      expect(set.name, '${lesson.publisher!.label}・${lesson.title}');
      expect(set.characters.map((c) => c.char).toList(), chars);
      expect(
        set.characters.map((c) => c.strokes).toList(),
        lesson.writingPractice.map((g) => g.strokes).toList(),
      );
    }

    final grade1 = writingSetsFor(kLessons.where((l) => l.grade == 1));
    final withWriting = kLessons.where(
      (l) => l.grade == 1 && l.writingPractice.isNotEmpty,
    );
    expect(grade1.length, withWriting.length);
    expect(grade1.first.name, '康康・貓咪');
    expect(grade1.first.characters.first.char, 'ㄅ');
    for (final symbol in const [
      'ㄅ', 'ㄆ', 'ㄇ', 'ㄉ', 'ㄧ', 'ㄠ', 'ㄈ', 'ㄏ', 'ㄓ', 'ㄔ', 'ㄨ', 'ㄚ', 'ㄜ',
    ]) {
      expect(hasTemplate(symbol), isTrue, reason: symbol);
      expect(templateFor(symbol)!.strokeCount, moe[symbol]);
    }
    final grade2 = writingSetsFor(kLessons.where((l) => l.grade == 2));
    expect(grade2, hasLength(72));
    expect(grade2.every((set) => set.characters.length >= 8), isTrue);
  });
}

bool _checkQuestion(
  String prompt,
  String answer,
  String explanation,
  List<String> options,
) {
  final readingParen = RegExp(r'（([^）]+)）').firstMatch(explanation);
  final statedReading = readingParen == null ? null : readingParen.group(1)!;

  final readingPrompt = RegExp(r'^「(.+)」的注音是哪一個？$').firstMatch(prompt);
  if (readingPrompt != null) {
    expect(explanation, contains('的注音是 $answer'));
    return true;
  }

  final whichChar = RegExp(r'^哪一個字念「(.+)」？$').firstMatch(prompt);
  if (whichChar != null) {
    expect(explanation, '${whichChar.group(1)} 是「$answer」。');
    return true;
  }

  final symbolInside = RegExp(r'^「(.+)」的注音裡，有哪一個符號？$').firstMatch(prompt);
  if (symbolInside != null) {
    expect(statedReading, isNotNull, reason: prompt);
    final bare = _bare(statedReading!);
    expect(bare.contains(answer), isTrue, reason: prompt);
    for (final option in options) {
      if (option == answer) continue;
      expect(bare.contains(option), isFalse, reason: '$prompt / $option');
    }
    return true;
  }

  final tone = RegExp(r'^「(.+)」是第幾聲？$').firstMatch(prompt);
  if (tone != null) {
    final readings = RegExp(r'[ㄅ-ㄩ]+[ˊˇˋ˙]*')
        .allMatches(explanation)
        .map((match) => match.group(0)!)
        .toList();
    expect(readings, isNotEmpty, reason: prompt);
    expect(answer, _toneName(readings.first), reason: '$prompt ${readings.first}');
    return true;
  }

  final initial = RegExp(r'^「(.+)」的聲母是？$').firstMatch(prompt);
  if (initial != null) {
    final readings = RegExp(r'[ㄅ-ㄩ]+[ˊˇˋ˙]*')
        .allMatches(explanation)
        .map((match) => match.group(0)!)
        .toList();
    expect(readings, isNotEmpty, reason: prompt);
    expect(_bare(readings.first).startsWith(answer), isTrue, reason: prompt);
    if (explanation.contains('聲母是')) {
      expect(explanation, contains('聲母是 $answer'));
    }
    return true;
  }

  final finalSound = RegExp(r'^本課裡，「(.+)」要練習的韻母是？$').firstMatch(prompt);
  if (finalSound != null) {
    expect(statedReading, isNotNull, reason: prompt);
    expect(explanation, contains('要練習的韻母是 $answer'));
    final bare = _bare(statedReading!);
    expect(bare.contains(answer), isTrue, reason: prompt);
    for (final option in options) {
      if (option == answer) continue;
      expect(bare.contains(option), isFalse, reason: '$prompt / $option');
    }
    return true;
  }

  final meaning = RegExp(r'^「(.+)」的意思最接近？$').firstMatch(prompt);
  if (meaning != null) {
    expect(explanation, contains(answer));
    expect(explanation, contains(meaning.group(1)));
    return true;
  }

  final sentence = RegExp(r'^哪一句用到了「(.+)」？$').firstMatch(prompt);
  if (sentence != null) {
    final term = sentence.group(1)!;
    expect(answer.contains(term), isTrue, reason: prompt);
    for (final option in options) {
      if (option == answer) continue;
      expect(option.contains(term), isFalse, reason: '$prompt / $option');
    }
    return true;
  }

  final statedInitial = RegExp(r'聲母是\s*([ㄅ-ㄩ]+)').firstMatch(explanation);
  if (statedInitial != null) {
    expect(answer, statedInitial.group(1), reason: prompt);
    return true;
  }
  final statedFinal = RegExp(r'韻母是\s*([ㄅ-ㄩ]+)').firstMatch(explanation);
  if (statedFinal != null) {
    expect(answer, statedFinal.group(1), reason: prompt);
    return true;
  }
  return false;
}

String _bare(String reading) => reading.replaceAll(RegExp(r'[ˊˇˋ˙]'), '');

String _toneName(String reading) {
  if (reading.contains('ˋ')) return '四聲';
  if (reading.contains('ˇ')) return '三聲';
  if (reading.contains('ˊ')) return '二聲';
  return '一聲';
}
