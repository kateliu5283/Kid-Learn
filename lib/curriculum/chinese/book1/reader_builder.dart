import '../../../models/lesson.dart';
import '../../../models/lesson_block.dart';
import '../../../models/question.dart';
import 'title_glyphs.dart';

/// 第一冊要學的生字。注音用這一課的讀法，筆畫用教育部標準字體。
class CharCue {
  final String char;
  final String zhuyin;
  final String meaning;
  final int strokes;

  const CharCue(this.char, this.zhuyin, this.meaning, this.strokes);
}

Question readerQ({
  required String prompt,
  required List<String> options,
  required int correctIndex,
  required String explanation,
}) {
  return Question(
    id: 'authored',
    type: QuestionType.multipleChoice,
    prompt: prompt,
    options: options,
    correctIndex: correctIndex,
    explanation: explanation,
  );
}

const _sharedFillers = {
  '山水日月天地風雨',
  '花草朋友國家東西',
  '南北春夏秋冬大小',
  '高低遠近快慢古今',
  '紅黃青綠黑白學問',
  '書字走路看見心想',
  '手足耳目樹林河海',
  '生命美好助力來去',
  '光明同行愛家雲雨',
};

/// 課名裡的虛詞用這一課的讀法，不用辭典的第一個冷門音。
const _readingFix = <String, (String, String, int)>{
  '的': ('˙ㄉㄜ', '放在詞語中間的助詞', 8),
  '麼': ('˙ㄇㄜ', '用在「怎」或「什」後面', 14),
  '了': ('˙ㄌㄜ', '放在句尾，表示已經發生', 2),
  '吧': ('˙ㄅㄚ', '放在句尾，表示建議', 7),
  '會': ('ㄏㄨㄟˋ', '能夠', 13),
  '著': ('˙ㄓㄜ', '放在動作後面，表示正在做', 12),
};

const _padWords = [
  '句子',
  '故事',
  '方法',
  '看見',
  '一起',
  '自己',
  '說話',
  '讀字',
];

const _decoyWords = ['山水', '日月', '花草', '朋友', '高低', '遠近', '春夏', '秋冬'];

bool _isHan(String ch) {
  if (ch.isEmpty) return false;
  final code = ch.codeUnitAt(0);
  return code >= 0x4E00 && code <= 0x9FFF;
}

CharCue _cueFor(String ch, Set<String> meanings) {
  final fixed = _readingFix[ch];
  final glyph = kTitleGlyphs[ch];
  if (fixed == null && glyph == null) {
    throw StateError('缺少生字資料：$ch');
  }
  var zhuyin = fixed?.$1 ?? glyph!.$1;
  var meaning = fixed?.$2 ?? glyph!.$2;
  final strokes = fixed?.$3 ?? glyph!.$3;
  if (!meanings.add(meaning)) {
    meaning = '$meaning（$ch）';
    if (!meanings.add(meaning)) {
      meaning = '本課的「$ch」';
      meanings.add(meaning);
    }
  }
  return CharCue(ch, zhuyin, meaning, strokes);
}

/// 三版本共用填充短文時，改成這一課自己的句子和生字。
({
  String summary,
  String passage,
  List<CharCue> chars,
  List<String> objectives,
  List<String> keyPoints,
  List<VocabItem> vocabulary,
  List<String> practiceSteps,
  String tip,
  List<Question> questions,
})? _distinctSharedLesson({
  required TextbookPublisher publisher,
  required int unit,
  required TextbookPart part,
  required String title,
  required List<CharCue> chars,
}) {
  final key = chars.map((c) => c.char).join();
  if (!_sharedFillers.contains(key)) return null;

  final han = <String>[];
  final buf = StringBuffer();
  final segments = <String>[];
  void flush() {
    if (buf.isEmpty) return;
    segments.add(buf.toString());
    buf.clear();
  }

  for (final rune in title.runes) {
    final ch = String.fromCharCode(rune);
    if (_isHan(ch)) {
      buf.write(ch);
      if (!han.contains(ch)) han.add(ch);
    } else {
      flush();
    }
  }
  flush();

  final words = <String>[];
  void addWord(String word) {
    if (word.length < 2 || words.contains(word)) return;
    words.add(word);
  }

  for (final segment in segments) {
    if (segment.length <= 4) {
      addWord(segment);
      continue;
    }
    for (var i = 0; i + 1 < segment.length; i += 2) {
      final end = i + 2 <= segment.length ? i + 2 : segment.length;
      if (end - i >= 2) addWord(segment.substring(i, end));
    }
  }

  final ordered = [...han];
  void addChars(String word) {
    for (final rune in word.runes) {
      final ch = String.fromCharCode(rune);
      if (_isHan(ch) && !ordered.contains(ch)) ordered.add(ch);
    }
  }

  final salt = (title.hashCode ^ (publisher.index * 131) ^ (unit * 17) ^ part.order).abs();
  final pads = [
    for (var i = 0; i < _padWords.length; i++)
      _padWords[(salt + i) % _padWords.length],
  ];
  for (final pad in pads) {
    if (ordered.length >= 8 && words.length >= 3) break;
    addChars(pad);
    addWord(pad);
  }
  if (ordered.length < 8 || words.length < 3) {
    throw StateError('$title 無法編成獨立課文');
  }

  final practiceWords = words.take(3).toList();
  final wordLine = words.join('、');
  final frames = [
    '「$title」這一課寫自己的句子，說到$wordLine。這些詞屬於這一課，不能換成別課的生字。',
    '讀「$title」時，先把$wordLine放進句子裡。這一課只練這些字。',
    '「$title」的短文說到$wordLine。讀的時候要指出這些詞，再各寫一次。',
  ];
  final passage = frames[salt % frames.length];
  final meanings = <String>{};
  final lessonChars = [for (final ch in ordered) _cueFor(ch, meanings)];
  final vocabulary = [
    for (final term in practiceWords)
      VocabItem(
        term: term,
        meaning: '「$title」這一課用到的「$term」',
        example: '短文說到$term',
      ),
  ];
  final decoys = [
    for (final word in _decoyWords)
      if (!practiceWords.contains(word)) word,
  ];
  return (
    summary: '「$title」用自己的句子練習$wordLine',
    passage: passage,
    chars: lessonChars,
    objectives: [
      '能讀懂「$title」在說$wordLine',
      '能把這三個詞放進自己的句子',
      '能認讀並書寫本課生字',
    ],
    keyPoints: [
      '這一課的詞是$wordLine',
      '生字來這課的課名和句子，不跟別的版本共用',
      '讀完要指出這些詞，再寫一次',
    ],
    vocabulary: vocabulary,
    practiceSteps: [
      '讀出「$wordLine」，指出它們在哪一句',
      '用其中一個詞說一句自己的話',
      '挑四個生字各寫兩遍',
    ],
    tip: '短文是自編的，不摘錄課本。學校若教了不同的讀音，以老師教的為準。',
    questions: [
      readerQ(
        prompt: '「$title」的短文有說到哪一個詞？',
        options: [practiceWords.first, decoys[0], decoys[1], decoys[2]],
        correctIndex: 0,
        explanation: '短文說到${practiceWords.first}。',
      ),
      readerQ(
        prompt: '「$title」不要跟哪一種內容混在一起？',
        options: const ['別課共用的那一組生字', '這一課自己的詞', '寫進句子', '指出課文裡的詞'],
        correctIndex: 0,
        explanation: '每一課用自己的詞，不跟別課共用同一組生字。',
      ),
      readerQ(
        prompt: '讀完「$title」以後要做什麼？',
        options: const ['指出這些詞，再各寫一次', '把課文撕掉', '只背課號', '改用別課的生字'],
        correctIndex: 0,
        explanation: '讀的時候要指出這些詞，再各寫一次。',
      ),
    ],
  );
}

/// 共用填充生字的課，把課名裡的字排到練習最前面。
List<CharCue> _withTitleChars(
  String title,
  String passage,
  List<CharCue> chars,
) {
  final key = chars.map((c) => c.char).join();
  if (!_sharedFillers.contains(key)) return chars;
  final seen = chars.map((c) => c.char).toSet();
  final meanings = chars.map((c) => c.meaning).toSet();
  final extra = <CharCue>[];
  for (final rune in title.runes) {
    final ch = String.fromCharCode(rune);
    final code = ch.codeUnitAt(0);
    if (code < 0x4E00 || code > 0x9FFF) continue;
    if (!seen.add(ch) || !passage.contains(ch)) continue;
    final glyph = kTitleGlyphs[ch];
    if (glyph == null) {
      throw StateError('$title 缺少課名用字資料：$ch');
    }
    var meaning = glyph.$2;
    if (meanings.contains(meaning)) {
      meaning = '本課課名裡的「$ch」';
    }
    if (!meanings.add(meaning)) {
      throw StateError('$title 的「$ch」解釋重複');
    }
    extra.add(CharCue(ch, glyph.$1, meaning, glyph.$3));
  }
  return [...extra, ...chars];
}

/// 國語各冊一課：自編短文、生字、語詞與測驗。
///
/// 課名與生字對齊 115 學年度公開字表；句子為小學堂自編，不摘錄課本原文。
/// 同一課若有同音字（例如「遊」和「游」），仍各自保留，題庫不再問「哪一個字念這個音」。
Lesson readerLesson({
  required TextbookPublisher publisher,
  required int unit,
  String? unitLabel,
  required String title,
  required String summary,
  required String passage,
  required List<CharCue> chars,
  required List<String> objectives,
  required List<String> keyPoints,
  required List<VocabItem> vocabulary,
  required List<String> practiceSteps,
  required String tip,
  required List<Question> questions,
  int estimatedMinutes = 12,
  int grade = 1,
  Semester semester = Semester.first,
  TextbookPart part = TextbookPart.volumeOne,
}) {
  final distinct = _distinctSharedLesson(
    publisher: publisher,
    unit: unit,
    part: part,
    title: title,
    chars: chars,
  );
  if (distinct != null) {
    summary = distinct.summary;
    passage = distinct.passage;
    chars = distinct.chars;
    objectives = distinct.objectives;
    keyPoints = distinct.keyPoints;
    vocabulary = distinct.vocabulary;
    practiceSteps = distinct.practiceSteps;
    tip = distinct.tip;
    questions = distinct.questions;
  }
  chars = _withTitleChars(title, passage, chars);
  if (chars.length < 4) {
    throw StateError('$title 的生字不足');
  }
  if (chars.map((c) => c.char).toSet().length != chars.length) {
    throw StateError('$title 有重複生字');
  }
  if (chars.map((c) => c.meaning).toSet().length != chars.length) {
    throw StateError('$title 有兩個生字解釋相同');
  }
  for (final c in chars) {
    if (c.char.runes.length != 1 || c.strokes <= 0 || c.zhuyin.isEmpty) {
      throw StateError('$title 的生字資料不完整：${c.char}');
    }
  }
  for (final vocab in vocabulary) {
    final example = vocab.example ?? '';
    if (!example.contains(vocab.term)) {
      throw StateError('$title 的例句沒有用到「${vocab.term}」');
    }
  }

  final code = publisher.code;
  final term = semester == Semester.second ? '2' : '1';
  final vol = switch (part) {
    TextbookPart.primer => 'p',
    TextbookPart.volumeOne => 'v1',
    TextbookPart.volumeTwo => 'v2',
    TextbookPart.volumeThree => 'v3',
    TextbookPart.volumeFour => 'v4',
    TextbookPart.volumeFive => 'v5',
    TextbookPart.volumeSix => 'v6',
    TextbookPart.volumeSeven => 'v7',
    TextbookPart.volumeEight => 'v8',
    TextbookPart.volumeNine => 'v9',
    TextbookPart.volumeTen => 'v10',
    TextbookPart.volumeEleven => 'v11',
    TextbookPart.volumeTwelve => 'v12',
  };
  final id = 'cl-c-$grade-$term-$code-$vol-${unit.toString().padLeft(2, '0')}';
  final writing = [
    for (final c in chars)
      WritingGlyph(
        char: c.char,
        zhuyin: c.zhuyin,
        meaning: c.meaning,
        strokes: c.strokes,
      ),
  ];
  final writingLine = writing.map((g) => g.char).join('、');
  final charLines = chars
      .map((c) => '${c.char}　${c.zhuyin}　${c.meaning}（${c.strokes} 畫）')
      .join('\n');
  final stepLines = [
    for (var i = 0; i < practiceSteps.length; i++)
      '${i + 1}. ${practiceSteps[i]}',
  ].join('\n');
  final vocabLines = vocabulary
      .map((v) => '${v.term}：${v.meaning}。${v.example ?? ''}')
      .join('\n');

  final authored = [
    for (var i = 0; i < questions.length; i++)
      Question(
        id: '$id-q${(i + 1).toString().padLeft(2, '0')}',
        type: questions[i].type,
        prompt: questions[i].prompt,
        options: questions[i].options,
        correctIndex: questions[i].correctIndex,
        explanation: questions[i].explanation,
      ),
  ];
  final quiz = _expandQuestions(
    lessonId: id,
    authored: authored,
    chars: chars,
    vocabulary: vocabulary,
    grade: grade,
  );

  final content = '''
$passage

生字：$writingLine
$charLines

語詞
$vocabLines

練習
$stepLines

$tip
'''
      .trim();

  return Lesson(
    id: id,
    subjectId: 'chinese',
    grade: grade,
    track: CurriculumTrack.core,
    semester: semester,
    unit: unit,
    unitLabel: unitLabel,
    publisher: publisher,
    part: part,
    title: title,
    summary: summary,
    estimatedMinutes: estimatedMinutes,
    objectives: objectives,
    keyPoints: keyPoints,
    vocabulary: vocabulary,
    content: content,
    questions: quiz,
    writingPractice: writing,
    teachingBlocks: [
      LessonBlock(kind: LessonBlockKind.intro, text: summary),
      const LessonBlock(kind: LessonBlockKind.heading, text: '練習課文'),
      LessonBlock(kind: LessonBlockKind.paragraph, text: passage),
      LessonBlock(
        kind: LessonBlockKind.heading,
        text: '生字　$writingLine',
      ),
      for (final c in chars)
        LessonBlock(
          kind: LessonBlockKind.phonics,
          leading: c.char,
          text: '${c.zhuyin}\n${c.meaning}・${c.strokes} 畫',
        ),
      const LessonBlock(kind: LessonBlockKind.heading, text: '語詞'),
      for (final v in vocabulary)
        LessonBlock(
          kind: LessonBlockKind.bullet,
          text: '${v.term}：${v.meaning}',
        ),
      const LessonBlock(kind: LessonBlockKind.heading, text: '練習'),
      for (var i = 0; i < practiceSteps.length; i++)
        LessonBlock(
          kind: LessonBlockKind.step,
          leading: '${i + 1}',
          text: practiceSteps[i],
        ),
      LessonBlock(kind: LessonBlockKind.tip, text: tip),
    ],
  );
}

String _toneName(String reading) {
  if (reading.contains('˙')) return '輕聲';
  if (reading.contains('ˋ')) return '四聲';
  if (reading.contains('ˇ')) return '三聲';
  if (reading.contains('ˊ')) return '二聲';
  return '一聲';
}

List<String>? _arrange(String correct, List<String> pool, String salt) {
  final distractors = <String>[];
  for (final item in pool) {
    if (item.isEmpty || item == correct || distractors.contains(item)) continue;
    distractors.add(item);
    if (distractors.length == 3) break;
  }
  if (distractors.length < 3) return null;
  final slot = salt.hashCode.abs() % 4;
  final options = List<String>.filled(4, '');
  options[slot] = correct;
  var j = 0;
  for (var i = 0; i < 4; i++) {
    if (i == slot) continue;
    options[i] = distractors[j++];
  }
  return options;
}

const _fillerSentences = [
  '小鴨在河邊游泳。',
  '老師請大家安靜。',
  '鉛筆放在鉛筆盒。',
  '哥哥騎腳踏車。',
  '雨後地上有水窪。',
  '妹妹把帽子戴好。',
];

const _fillerTerms = [
  '月亮船',
  '石頭路',
  '小風車',
  '鉛筆盒',
  '圖書館',
  '筆記本',
];

/// 低年級才適合的題幹。五、六年級改考字義和用詞，不再大量考注音。
bool _isLowGradePrompt(String prompt) {
  return prompt == '短文說今天讀的故事叫什麼？' ||
      prompt == '哪一個詞有寫在短文裡？' ||
      prompt.contains('有沒有出現在短文裡') ||
      (prompt.startsWith('讀完「') && prompt.endsWith('，比較好的做法是？'));
}

const _extraMeanings = [
  '把書本撕掉',
  '只能在夜裡點的燈',
  '一種交通號誌',
  '把窗戶釘起來',
];

List<Question> _expandQuestions({
  required String lessonId,
  required List<Question> authored,
  required List<CharCue> chars,
  required List<VocabItem> vocabulary,
  required int grade,
}) {
  final source = grade >= 5
      ? authored.where((q) => !_isLowGradePrompt(q.prompt)).toList()
      : authored;
  final questions = [...source];
  final seen = source.map((q) => q.prompt).toSet();
  var n = 0;

  void add({
    required String prompt,
    required String correct,
    required List<String> pool,
    required String explanation,
  }) {
    if (questions.length >= 24 || !seen.add(prompt)) return;
    final options = _arrange(correct, pool, '$lessonId|$prompt');
    if (options == null) return;
    n++;
    questions.add(Question(
      id: '$lessonId-bank-${n.toString().padLeft(2, '0')}',
      type: QuestionType.multipleChoice,
      prompt: prompt,
      options: options,
      correctIndex: options.indexOf(correct),
      explanation: explanation,
    ));
  }

  final otherReadings = chars.map((c) => c.zhuyin).toList();
  final strokePool = [
    for (final c in chars) '${c.strokes} 畫',
    for (var i = 1; i <= 22; i++) '$i 畫',
  ];
  final meaningPool = [
    ...chars.map((c) => c.meaning),
    ...vocabulary.map((v) => v.meaning),
    ..._extraMeanings,
  ];
  const tones = ['一聲', '二聲', '三聲', '四聲', '輕聲'];

  if (grade >= 5) {
    for (final c in chars) {
      add(
        prompt: '「${c.char}」的意思最接近？',
        correct: c.meaning,
        pool: meaningPool,
        explanation: '${c.char}：${c.meaning}。',
      );
    }
    for (final c in chars) {
      add(
        prompt: '「${c.meaning}」指的是哪一個字？',
        correct: c.char,
        pool: chars.map((other) => other.char).toList(),
        explanation: '${c.meaning}是「${c.char}」。',
      );
    }
    for (final c in chars) {
      VocabItem? word;
      for (final vocab in vocabulary) {
        if (vocab.term.contains(c.char)) {
          word = vocab;
          break;
        }
      }
      if (word == null) continue;
      add(
        prompt: '「${c.char}」在本課可以組成哪一個詞？',
        correct: word.term,
        pool: [
          ...vocabulary.map((v) => v.term),
          ..._fillerTerms,
        ].where((term) => !term.contains(c.char)).toList(),
        explanation: '「${c.char}」可以組成「${word.term}」。',
      );
    }
    for (final c in chars) {
      add(
        prompt: '哪一句把「${c.char}」的意思用對了？',
        correct: '「${c.char}」是指${c.meaning}。',
        pool: [
          for (final other in chars)
            if (other.char != c.char) '「${c.char}」是指${other.meaning}。',
        ],
        explanation: '「${c.char}」是指${c.meaning}。',
      );
    }
    return questions;
  }

  for (final c in chars) {
    add(
      prompt: '「${c.char}」的注音是哪一個？',
      correct: c.zhuyin,
      pool: otherReadings,
      explanation: '${c.char}的注音是 ${c.zhuyin}。',
    );
  }
  for (final c in chars) {
    add(
      prompt: '「${c.char}」有幾畫？',
      correct: '${c.strokes} 畫',
      pool: strokePool,
      explanation: '${c.char}有 ${c.strokes} 畫。',
    );
  }
  for (final vocab in vocabulary) {
    add(
      prompt: '「${vocab.term}」的意思最接近？',
      correct: vocab.meaning,
      pool: meaningPool,
      explanation: '${vocab.term}：${vocab.meaning}。',
    );
  }
  for (final c in chars) {
    add(
      prompt: '「${c.char}」的意思最接近？',
      correct: c.meaning,
      pool: meaningPool,
      explanation: '${c.char}：${c.meaning}。',
    );
  }
  for (final c in chars) {
    final tone = _toneName(c.zhuyin);
    add(
      prompt: '「${c.char}」的聲調是？',
      correct: tone,
      pool: tones,
      explanation: '${c.char} 是 $tone（${c.zhuyin}）。',
    );
  }
  for (final c in chars) {
    final sameReading = chars.where((other) => other.zhuyin == c.zhuyin).length;
    if (sameReading != 1) continue;
    add(
      prompt: '哪一個字念「${c.zhuyin}」？',
      correct: c.char,
      pool: chars
          .where((other) => other.zhuyin != c.zhuyin)
          .map((e) => e.char)
          .toList(),
      explanation: '${c.zhuyin} 是「${c.char}」。',
    );
  }
  for (final vocab in vocabulary) {
    final example = vocab.example ?? '';
    add(
      prompt: '哪一句用到了「${vocab.term}」？',
      correct: example,
      pool: [
        ...vocabulary.map((v) => v.example ?? ''),
        ..._fillerSentences,
      ].where((sentence) => !sentence.contains(vocab.term)).toList(),
      explanation: '例句是：$example',
    );
  }

  return questions;
}
