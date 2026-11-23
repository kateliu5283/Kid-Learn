import 'package:flutter_test/flutter_test.dart';
import 'package:kid_learn/curriculum/catalog.dart';
import 'package:kid_learn/models/lesson.dart';
import 'package:kid_learn/models/lesson_block.dart';

void main() {
  test('五六年級自然社會英語對齊版本單元', () {
    expect(
      _titles(5, 'science', TextbookPublisher.kangxuan, Semester.first),
      ['太陽的祕密', '千變萬化的植物', '神奇的水溶液', '力與運動'],
    );
    expect(
      _titles(5, 'science', TextbookPublisher.kangxuan, Semester.second),
      ['動物的生存', '熱與物質', '聲音的世界', '星空與宇宙'],
    );
    expect(
      _titles(5, 'science', TextbookPublisher.hanlin, Semester.first),
      ['太陽與生活', '植物的構造與繁殖', '水溶液', '力與運動'],
    );
    expect(
      _titles(5, 'science', TextbookPublisher.hanlin, Semester.second),
      ['生物的繁殖', '熱與溫度', '聲音與樂器', '地球的夥伴'],
    );
    expect(
      _titles(5, 'science', TextbookPublisher.nani, Semester.first),
      ['觀測太陽', '植物世界', '水溶液的祕密', '運動和力'],
    );
    expect(
      _titles(5, 'science', TextbookPublisher.nani, Semester.second),
      ['動物怎麼生活', '物質與熱', '聲音的探討', '宇宙探索'],
    );

    expect(
      _titles(5, 'social', TextbookPublisher.kangxuan, Semester.first),
      ['臺灣我的家', '臺灣的自然環境與生活', '尋根探源話臺灣', '大航海時代的臺灣', '守護臺灣最美的風景'],
    );
    expect(
      _titles(5, 'social', TextbookPublisher.kangxuan, Semester.second),
      ['清帝國時期的臺灣', '近代臺灣的變遷', '民主生活與公民', '臺灣與世界'],
    );
    expect(
      _titles(5, 'social', TextbookPublisher.hanlin, Semester.first),
      ['臺灣登上國際舞臺', '成為清帝國的領土', '臺灣島的地理位置', '人與環境互動發展', '土地的利用與變遷'],
    );
    expect(
      _titles(5, 'social', TextbookPublisher.hanlin, Semester.second),
      ['開港之後的臺灣', '近代的社會變化', '民主政治與生活', '臺灣的國際連結'],
    );
    expect(
      _titles(5, 'social', TextbookPublisher.nani, Semester.first),
      ['認識臺灣的位置', '臺灣的史前與原住民族', '大航海時代', '清領時期的臺灣'],
    );
    expect(
      _titles(5, 'social', TextbookPublisher.nani, Semester.second),
      ['規則與權利', '近代生活的改變', '產業與工作', '和世界做鄰居'],
    );

    expect(
      _titles(5, 'english', TextbookPublisher.kangxuan, Semester.first),
      [
        'What Does He Look Like?',
        'How Do You Go to School?',
        'What Did You Do Last Weekend?',
        'Which Season Do You Like?',
        'What Do You Want to Be?',
      ],
    );
    expect(
      _titles(5, 'english', TextbookPublisher.kangxuan, Semester.second),
      [
        'Where Did You Go?',
        'How Often Do You Exercise?',
        'Which One Is Bigger?',
        'What Are You Going to Do?',
        'Could You Tell Me the Way?',
      ],
    );
    expect(
      _titles(5, 'english', TextbookPublisher.hanlin, Semester.first),
      [
        "What's He Like?",
        'How Do You Come to School?',
        'What Did You Do Yesterday?',
        'Which Season Do You Like?',
      ],
    );
    expect(
      _titles(5, 'english', TextbookPublisher.hanlin, Semester.second),
      [
        'Where Did You Go on Vacation?',
        'How Often Do You Read?',
        'What Are You Going to Do?',
        'What Do You Want to Be?',
      ],
    );
    expect(
      _titles(5, 'english', TextbookPublisher.nani, Semester.first),
      [
        'What Does She Do?',
        'How Do You Feel?',
        'Which Subject Do You Like?',
        'There Was a Party',
      ],
    );
    expect(
      _titles(5, 'english', TextbookPublisher.nani, Semester.second),
      [
        'What Time Did You Get Up?',
        'How Tall Are You?',
        'I Am Going to the Library',
        'Could You Help Me?',
      ],
    );

    expect(
      _titles(6, 'science', TextbookPublisher.kangxuan, Semester.first),
      ['電磁與能源', '岩石與礦物', '天氣的變化', '生物與環境'],
    );
    expect(
      _titles(6, 'science', TextbookPublisher.kangxuan, Semester.second),
      ['能量的轉換', '酸鹼與生活', '簡單機械', '地球的環境'],
    );
    expect(
      _titles(6, 'science', TextbookPublisher.hanlin, Semester.first),
      ['電與磁', '大地的岩石', '天氣觀測', '生態系'],
    );
    expect(
      _titles(6, 'science', TextbookPublisher.hanlin, Semester.second),
      ['能源與永續', '水溶液的酸鹼', '槓桿與輪軸', '守護地球'],
    );
    expect(
      _titles(6, 'science', TextbookPublisher.nani, Semester.first),
      ['電磁作用', '岩層與化石', '天氣與氣候', '環境與生物'],
    );
    expect(
      _titles(6, 'science', TextbookPublisher.nani, Semester.second),
      ['能量的形式', '酸鹼鹽', '力與簡單機械', '環境變遷'],
    );

    expect(
      _titles(6, 'social', TextbookPublisher.kangxuan, Semester.first),
      ['世界的地理環境', '臺灣的產業發展', '全球關連', '公民與法律'],
    );
    expect(
      _titles(6, 'social', TextbookPublisher.kangxuan, Semester.second),
      ['人口、都市與生活', '媒體與公共議題', '永續發展', '走向未來的公民'],
    );
    expect(
      _titles(6, 'social', TextbookPublisher.hanlin, Semester.first),
      ['世界五大洲', '產業與貿易', '國際交流', '權利與義務'],
    );
    expect(
      _titles(6, 'social', TextbookPublisher.hanlin, Semester.second),
      ['人口與都市', '環境與永續', '多元文化', '我的公民行動'],
    );
    expect(
      _titles(6, 'social', TextbookPublisher.nani, Semester.first),
      ['認識世界', '臺灣的經濟', '和世界做鄰居', '民主與法治'],
    );
    expect(
      _titles(6, 'social', TextbookPublisher.nani, Semester.second),
      ['社會變遷', '資源與環境', '文化多樣性', '畢業前的公民課'],
    );

    expect(
      _titles(6, 'english', TextbookPublisher.kangxuan, Semester.first),
      [
        'What Were You Doing?',
        'How Long Does It Take?',
        'Have You Ever Tried It?',
        'What Should I Do?',
        'May I Help You?',
      ],
    );
    expect(
      _titles(6, 'english', TextbookPublisher.kangxuan, Semester.second),
      [
        'If It Rains, I Will Stay Home',
        'How Can We Save the Earth?',
        'What Do You Think?',
        "I'd Like to Be a Teacher",
        'See You Next Year',
      ],
    );
    expect(
      _titles(6, 'english', TextbookPublisher.hanlin, Semester.first),
      [
        'What Was She Doing?',
        'How Long Does It Take?',
        'Have You Ever Been There?',
        'You Should Rest',
      ],
    );
    expect(
      _titles(6, 'english', TextbookPublisher.hanlin, Semester.second),
      ['If It Rains', 'Save the Earth', "I Think It's Fair", 'Good Luck'],
    );
    expect(
      _titles(6, 'english', TextbookPublisher.nani, Semester.first),
      [
        'What Were They Doing?',
        'How Long Have You Learned English?',
        'You Should Drink Water',
        'Have You Finished?',
      ],
    );
    expect(
      _titles(6, 'english', TextbookPublisher.nani, Semester.second),
      [
        'If It Is Rainy, I Will Read',
        'How Can We Save Water?',
        'I Think It Is Fair',
        'Good Luck Next Year',
      ],
    );

    for (final grade in [5, 6]) {
      final books = kLessons.where(
        (l) =>
            l.grade == grade &&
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
    }

    for (final prefix in ['ex-en', 'ex-sc', 'ex-so']) {
      expect(kLessons.where((l) => l.id.startsWith('$prefix-5')), isEmpty);
      expect(kLessons.where((l) => l.id.startsWith('$prefix-6')), isEmpty);
    }
    expect(kLessons.where((l) => l.id == 'ex-li-5-1-1'), hasLength(1));
    expect(kLessons.where((l) => l.id == 'ex-li-6-2-1'), hasLength(1));
    expect(kLessons.where((l) => l.id == 'sc-g5-1-kx-u01').single.grade, 5);
    expect(kLessons.where((l) => l.id == 'sc-g6-1-kx-u01').single.grade, 6);

    final allIds = kLessons.map((l) => l.id).toList();
    expect(allIds.toSet().length, allIds.length);
  });
}

List<String> _titles(
  int grade,
  String subject,
  TextbookPublisher publisher,
  Semester semester,
) {
  return kLessons
      .where(
        (l) =>
            l.grade == grade &&
            l.subjectId == subject &&
            l.publisher == publisher &&
            l.semester == semester,
      )
      .map((l) => l.title)
      .toList();
}
