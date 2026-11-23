import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/catalog.dart';
import 'package:kid_learn/models/lesson.dart';
import 'package:kid_learn/models/lesson_block.dart';

void main() {
  test('四年級自然社會英語對齊版本單元', () {
    expect(
      _titles('science', TextbookPublisher.kangxuan, Semester.first),
      ['地表的靜與動', '水生生物與環境', '有趣的聲光現象', '好玩的電路'],
    );
    expect(
      _titles('science', TextbookPublisher.kangxuan, Semester.second),
      ['月相與生活', '熱對物質的影響', '生活中的力', '水的移動'],
    );
    expect(
      _titles('science', TextbookPublisher.hanlin, Semester.first),
      ['閃亮的天空', '水域環境', '物質變變變', '聲光世界真有趣'],
    );
    expect(
      _titles('science', TextbookPublisher.hanlin, Semester.second),
      ['生活中的力', '水的奇妙現象', '變動的大地', '能源與電路'],
    );
    expect(
      _titles('science', TextbookPublisher.nani, Semester.first),
      ['地球的夥伴——日月星辰', '水中世界', '聲音與光', '電路好好玩'],
    );
    expect(
      _titles('science', TextbookPublisher.nani, Semester.second),
      ['物質的變化', '力的現象', '奇妙的水', '變動的大地'],
    );

    expect(
      _titles('social', TextbookPublisher.kangxuan, Semester.first),
      ['家鄉的位置', '家鄉的地形與氣候', '家鄉的居民', '家鄉的開發'],
    );
    expect(
      _titles('social', TextbookPublisher.kangxuan, Semester.second),
      ['家鄉的產業', '交通與生活', '傳統與節慶', '家鄉的改變'],
    );
    expect(
      _titles('social', TextbookPublisher.hanlin, Semester.first),
      ['臺灣的位置', '臺灣的地形', '臺灣的氣候', '人口與生活'],
    );
    expect(
      _titles('social', TextbookPublisher.hanlin, Semester.second),
      ['臺灣的產業', '臺灣的交通', '臺灣的文化', '臺灣的未來'],
    );
    expect(
      _titles('social', TextbookPublisher.nani, Semester.first),
      ['認識臺灣', '臺灣的自然環境', '臺灣的居民', '生活與工作'],
    );
    expect(
      _titles('social', TextbookPublisher.nani, Semester.second),
      ['產業與生活', '交通的改變', '節慶與文化', '守護家鄉'],
    );

    expect(
      _titles('english', TextbookPublisher.kangxuan, Semester.first),
      [
        'What Time Is It?',
        'What Do You Do?',
        'Where Are You Going?',
        "How's the Weather?",
        'What Do You Want?',
      ],
    );
    expect(
      _titles('english', TextbookPublisher.kangxuan, Semester.second),
      [
        'What Did You Do?',
        'Where Were You?',
        'How Much Is It?',
        "What's the Matter?",
        'What Are You Going to Do?',
      ],
    );
    expect(
      _titles('english', TextbookPublisher.hanlin, Semester.first),
      [
        'What Time Is It?',
        'What Are You Doing?',
        'Where Is It?',
        "How's the Weather?",
      ],
    );
    expect(
      _titles('english', TextbookPublisher.hanlin, Semester.second),
      [
        'What Did You Do Yesterday?',
        'How Much Are They?',
        "What's Wrong?",
        'What Will You Do?',
      ],
    );
    expect(
      _titles('english', TextbookPublisher.nani, Semester.first),
      [
        'What Day Is Today?',
        'There Is a Cat',
        'Do You Like Spring?',
        'I Have a Cold',
      ],
    );
    expect(
      _titles('english', TextbookPublisher.nani, Semester.second),
      [
        'She Is Reading',
        'How Is the Weather?',
        'I Want Some Water',
        'Let Us Go to the Park',
      ],
    );

    final books = kLessons.where(
      (l) =>
          l.grade == 4 &&
          (l.subjectId == 'science' ||
              l.subjectId == 'social' ||
              l.subjectId == 'english'),
    );
    expect(books.map((l) => l.id).toSet().length, books.length);
    for (final lesson in books) {
      expect(lesson.publisher, isNotNull, reason: lesson.id);
      expect(lesson.id.startsWith('ex-'), isFalse, reason: lesson.id);
      expect(lesson.content.contains('everyday'), isFalse, reason: lesson.id);
      expect(lesson.objectives.length, greaterThanOrEqualTo(2));
      expect(lesson.keyPoints.length, greaterThanOrEqualTo(2));
      expect(lesson.questions.length, greaterThanOrEqualTo(6));
      expect(
        lesson.teachingBlocks.map((b) => b.kind).toSet(),
        containsAll([
          LessonBlockKind.intro,
          LessonBlockKind.paragraph,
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
        expect(q.explanation, isNotEmpty);
      }
      for (final vocab in lesson.vocabulary) {
        expect(vocab.example, contains(vocab.term), reason: lesson.id);
      }
    }

    expect(kLessons.where((l) => l.id.startsWith('ex-en-4')), isEmpty);
    expect(kLessons.where((l) => l.id.startsWith('ex-sc-4')), isEmpty);
    expect(kLessons.where((l) => l.id.startsWith('ex-so-4')), isEmpty);
    expect(
      kLessons.where((l) => l.id == 'sc-g4-1-kx-u01').single.grade,
      4,
    );

    final allIds = kLessons.map((l) => l.id).toList();
    expect(allIds.toSet().length, allIds.length);
  });
}

List<String> _titles(
  String subject,
  TextbookPublisher publisher,
  Semester semester,
) {
  return kLessons
      .where(
        (l) =>
            l.subjectId == subject &&
            l.grade == 4 &&
            l.publisher == publisher &&
            l.semester == semester,
      )
      .map((l) => l.title)
      .toList();
}
