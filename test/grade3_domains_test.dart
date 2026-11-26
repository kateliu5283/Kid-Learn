import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/catalog.dart';
import 'package:kid_learn/models/lesson.dart';
import 'package:kid_learn/models/lesson_block.dart';

void main() {
  test('三年級自然社會英語對齊三版本單元', () {
    expect(
      _titles('science', TextbookPublisher.kangxuan, Semester.first),
      ['多采多姿的植物', '生活中的力', '奇妙的空氣', '廚房裡的科學'],
    );
    expect(
      _titles('science', TextbookPublisher.kangxuan, Semester.second),
      ['田園樂', '溫度變化對物質的影響', '我是動物解說員', '天氣變變變'],
    );
    expect(
      _titles('science', TextbookPublisher.hanlin, Semester.first),
      ['植物大發現', '奇妙的溶解', '風與空氣', '磁鐵好好玩'],
    );
    expect(
      _titles('science', TextbookPublisher.hanlin, Semester.second),
      ['快樂小農夫', '千變萬化的水', '天氣停看聽', '動物王國'],
    );
    expect(
      _titles('science', TextbookPublisher.nani, Semester.first),
      ['認識植物', '空氣和水', '認識動物', '磁鐵'],
    );
    expect(
      _titles('science', TextbookPublisher.nani, Semester.second),
      ['種菜好好玩', '溫度與物質變化的關係', '天氣特派員', '廚房中的科學'],
    );

    expect(
      _titles('social', TextbookPublisher.kangxuan, Semester.first),
      ['我的家庭', '家庭與倫理', '自治與安全', '學習與成長', '和諧的相處', '學校與我'],
    );
    expect(
      _titles('social', TextbookPublisher.kangxuan, Semester.second),
      ['我們居住的地方', '居住地方的風貌', '消費與生活', '消費與選擇', '家鄉的地名', '家鄉的故事'],
    );
    expect(
      _titles('social', TextbookPublisher.hanlin, Semester.first),
      ['三年級的我', '學習真有趣', '校園規範與班級自治', '角色你我他', '快樂成長的童年'],
    );
    expect(
      _titles('social', TextbookPublisher.hanlin, Semester.second),
      ['我居住的地方', '多元的生活空間', '生活中的各行各業', '生活與工作的轉變', '儲蓄與消費的選擇'],
    );
    expect(
      _titles('social', TextbookPublisher.nani, Semester.first),
      ['我的新學習', '學校生活', '我的家庭', '與人共好'],
    );
    expect(
      _titles('social', TextbookPublisher.nani, Semester.second),
      ['居住的地方', '生活中的互動', '生活中的消費', '地名的由來與地方的故事'],
    );

    expect(
      _titles('english', TextbookPublisher.kangxuan, Semester.first),
      [
        "What's Your Name?",
        'How Old Are You?',
        'Are You Hungry?',
        "What's This?",
        'What Color Is It?',
      ],
    );
    expect(
      _titles('english', TextbookPublisher.kangxuan, Semester.second),
      ['Is It a Cat?', 'Can You Dance?', "Who's He?", 'Is He a Teacher?'],
    );
    expect(
      _titles('english', TextbookPublisher.hanlin, Semester.first),
      [
        "What's Your Name?",
        'How Old Are You?',
        "What's This?",
        'What Color Is It?'
      ],
    );
    expect(
      _titles('english', TextbookPublisher.hanlin, Semester.second),
      ['Is That a Dog?', 'Can You Swim?', "Who's She?", 'Is He a Teacher?'],
    );
    expect(
      _titles('english', TextbookPublisher.nani, Semester.first),
      [
        'Hello, How Are You?',
        'This Is My Family',
        'I Like Apples',
        'How Many Pencils?',
      ],
    );
    expect(
      _titles('english', TextbookPublisher.nani, Semester.second),
      [
        'Where Is My Bag?',
        'I Can Swim',
        'What Do You Have?',
        'It Is Red',
      ],
    );

    final books = kLessons.where(
      (l) =>
          l.grade == 3 &&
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

    expect(
      kLessons.where((l) => l.id == 'sc-g3-1-kx-u01').single.editionLabel,
      '康軒 · 3上 第 1 單元',
    );
    final allIds = kLessons.map((l) => l.id).toList();
    expect(allIds.toSet().length, allIds.length);
  });
}

List<String> _titles(
    String subject, TextbookPublisher publisher, Semester semester) {
  final lessons = kLessons
      .where((l) =>
          l.subjectId == subject &&
          l.grade == 3 &&
          l.publisher == publisher &&
          l.semester == semester)
      .toList()
    ..sort((a, b) => a.unit!.compareTo(b.unit!));
  return lessons.map((l) => l.title).toList();
}
