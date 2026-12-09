import '../../../models/lesson.dart';
import '../../../models/lesson_block.dart';
import '../../../models/question.dart';

/// 本課要認的注音，附一個生活例字。
class SymbolCue {
  final String symbol;
  final String word;
  final String reading;

  const SymbolCue(this.symbol, this.word, this.reading);
}

Question primerQ({
  required String id,
  required String prompt,
  required List<String> options,
  required int correctIndex,
  required String explanation,
}) {
  return Question(
    id: id,
    type: QuestionType.multipleChoice,
    prompt: prompt,
    options: options,
    correctIndex: correctIndex,
    explanation: explanation,
  );
}

/// 首冊複習／統整課：沒有新的本課生字，只匯總前面幾課。
bool isPrimerReviewLesson(Lesson lesson) =>
    lesson.subjectId == 'chinese' &&
    lesson.part == TextbookPart.primer &&
    (lesson.title.startsWith('複習') || lesson.title.contains('統整'));


/// 課卡摘要：本課符號以「、」分隔，結合韻（ㄧㄡ、ㄧㄚ）合寫不拆。
String primerSummaryWithSymbols(List<SymbolCue> symbols, String theme) {
  final symbolLine = symbols.map((s) => s.symbol).join('、');
  return '認識 $symbolLine，$theme';
}

/// 若摘要已寫「認識 …，主題」，改用本課 symbols 重組符號段，避免復韻被拆開。
String normalizePrimerSummary(String summary, List<SymbolCue> symbols) {
  final theme = RegExp(r'，(.+)$').firstMatch(summary)?.group(1);
  if (theme == null || theme.isEmpty) return summary;
  if (!summary.startsWith('認識')) return summary;
  return primerSummaryWithSymbols(symbols, theme);
}

/// 國語首冊一課：自編練習短文、符號卡、練習步驟與測驗。
///
/// 課次與符號範圍對齊各版本公開教學計畫；句子為小學堂自編，不摘錄課本原文。
/// [isReview] 為 true 時不出現「本課生字」，改成前面幾課符號的匯總練習。
Lesson primerLesson({
  required TextbookPublisher publisher,
  required int unit,
  required String title,
  required String summary,
  required String passage,
  required List<SymbolCue> symbols,
  required List<String> objectives,
  required List<String> keyPoints,
  required List<VocabItem> vocabulary,
  required List<String> practiceSteps,
  required String tip,
  required List<Question> questions,
  bool isReview = false,
  int estimatedMinutes = 12,
}) {
  final code = publisher.code;
  final resolvedSummary = normalizePrimerSummary(summary, symbols);
  final symbolLine = symbols.map((s) => s.symbol).join('、');
  final phonicsLines = symbols
      .map((s) => '${s.symbol}　${s.word}　${s.reading}')
      .join('\n');
  final stepLines = [
    for (var i = 0; i < practiceSteps.length; i++) '${i + 1}. ${practiceSteps[i]}',
  ].join('\n');

  final id = 'cl-c-1-1-$code-${unit.toString().padLeft(2, '0')}';
  final writing = _writingGlyphs(symbols);
  final writingLine = writing.map((g) => g.char).join('、');
  final quiz = _expandQuestions(
    lessonId: id,
    authored: questions,
    symbols: symbols,
    vocabulary: vocabulary,
  );

  final symbolHeading = isReview ? '複習符號（前面幾課）' : '本課符號';
  final content = isReview
      ? '''
$passage

$symbolHeading：$symbolLine
$phonicsLines

匯總練習
這些是前面幾課學過的符號，再認、再念、再寫：$symbolLine。

練習
$stepLines

$tip
'''.trim()
      : '''
$passage

本課符號：$symbolLine
$phonicsLines

生字：$writingLine

練習
$stepLines

$tip
'''.trim();

  return Lesson(
    id: id,
    subjectId: 'chinese',
    grade: 1,
    track: CurriculumTrack.core,
    semester: Semester.first,
    unit: unit,
    publisher: publisher,
    part: TextbookPart.primer,
    title: title,
    summary: resolvedSummary,
    estimatedMinutes: estimatedMinutes,
    objectives: objectives,
    keyPoints: keyPoints,
    vocabulary: vocabulary,
    content: content,
    questions: quiz,
    writingPractice: writing,
    teachingBlocks: [
      LessonBlock(kind: LessonBlockKind.intro, text: resolvedSummary),
      const LessonBlock(kind: LessonBlockKind.heading, text: '練習課文'),
      LessonBlock(kind: LessonBlockKind.paragraph, text: passage),
      LessonBlock(
        kind: LessonBlockKind.heading,
        text: '$symbolHeading　$symbolLine',
      ),
      for (final s in symbols)
        LessonBlock(
          kind: LessonBlockKind.phonics,
          leading: s.symbol,
          text: '${s.word}\n${s.reading}',
        ),
      if (isReview) ...[
        const LessonBlock(kind: LessonBlockKind.heading, text: '匯總練習'),
        LessonBlock(
          kind: LessonBlockKind.paragraph,
          text:
              '複習課沒有新的生字。這些是前面幾課學過的符號，再認、再念，也可在手寫裡再練一次：$symbolLine。',
        ),
      ] else ...[
        LessonBlock(
          kind: LessonBlockKind.heading,
          text: '生字　$writingLine',
        ),
        LessonBlock(
          kind: LessonBlockKind.paragraph,
          text: '首冊生字是注音符號，可在「生字手寫」裡一筆一畫練習：$writingLine。',
        ),
      ],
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

const _initials = 'ㄅㄆㄇㄈㄉㄊㄋㄌㄍㄎㄏㄐㄑㄒㄓㄔㄕㄖㄗㄘㄙ';

const _extraReadings = [
  'ㄅㄚ',
  'ㄆㄛ',
  'ㄇㄚ',
  'ㄈㄥ',
  'ㄉㄧˋ',
  'ㄊㄚ',
  'ㄋㄧˊ',
  'ㄌㄧˋ',
  'ㄍㄨˇ',
  'ㄎㄜˋ',
  'ㄏㄨㄚ',
  'ㄐㄧˇ',
  'ㄑㄧˊ',
  'ㄒㄧㄝˋ',
  'ㄓˋ',
  'ㄔˊ',
  'ㄕˊ',
  'ㄖˊ',
  'ㄗㄞˇ',
  'ㄘˋ',
  'ㄙㄢˊ',
  'ㄧˋ',
  'ㄨˊ',
  'ㄩˇ',
  'ㄚˊ',
  'ㄛˋ',
  'ㄜˇ',
  'ㄝˋ',
  'ㄞˇ',
  'ㄟˊ',
  'ㄠˋ',
  'ㄡˊ',
  'ㄢˇ',
  'ㄣˋ',
  'ㄤˇ',
  'ㄥˊ',
];

const _extraWords = ['八', '不', '上', '下', '口', '手', '山', '水', '火', '土', '白', '石'];

const _extraMeanings = [
  '把兩樣東西交換',
  '很晚才起床',
  '一種天氣儀器',
  '把書本撕掉',
  '只能在夜裡說的話',
  '一種交通號誌',
];

/// 單音是否為聲母（不含結合韻、韻母）。
bool isZhuyinInitial(String symbol) =>
    symbol.length == 1 && _initials.contains(symbol);

/// 去掉聲調符號的注音。
String bareZhuyinReading(String reading) =>
    reading.replaceAll(RegExp(r'[ˊˇˋ˙]'), '');

bool _isInitial(String symbol) => isZhuyinInitial(symbol);

String _bareReading(String reading) => bareZhuyinReading(reading);

/// 錯誤選項不能也出現在這個字的注音裡，避免一題有兩個都說得通的答案。
bool _symbolInsideReading(String reading, String symbol) =>
    _bareReading(reading).contains(symbol);

String _toneName(String reading) {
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

List<Question> _expandQuestions({
  required String lessonId,
  required List<Question> authored,
  required List<SymbolCue> symbols,
  required List<VocabItem> vocabulary,
}) {
  final questions = [...authored];
  final seen = authored.map((q) => q.prompt).toSet();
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

  final readings = [...symbols.map((s) => s.reading), ..._extraReadings];
  const extraSymbols = [
    'ㄅ', 'ㄆ', 'ㄇ', 'ㄈ', 'ㄉ', 'ㄊ', 'ㄋ', 'ㄌ', 'ㄍ', 'ㄎ', 'ㄏ',
    'ㄐ', 'ㄑ', 'ㄒ', 'ㄚ', 'ㄛ', 'ㄜ', 'ㄝ', 'ㄞ', 'ㄟ', 'ㄠ', 'ㄡ',
    'ㄢ', 'ㄣ', 'ㄤ', 'ㄥ', 'ㄧㄚ', 'ㄨㄛ', 'ㄩㄝ',
  ];
  final symbolPool = [...symbols.map((s) => s.symbol), ...extraSymbols];
  final meanings = [
    ...vocabulary.map((v) => v.meaning),
    ..._extraMeanings,
  ];
  const tones = ['一聲', '二聲', '三聲', '四聲'];

  for (final s in symbols) {
    final otherWords = symbols
        .where((other) => other.reading != s.reading)
        .map((other) => other.word)
        .followedBy(_extraWords);
    add(
      prompt: '「${s.word}」的注音是哪一個？',
      correct: s.reading,
      pool: readings,
      explanation: '${s.word}的注音是 ${s.reading}。',
    );
    add(
      prompt: '哪一個字念「${s.reading}」？',
      correct: s.word,
      pool: otherWords.toList(),
      explanation: '${s.reading} 是「${s.word}」。',
    );
    add(
      prompt: '「${s.word}」的注音裡，有哪一個符號？',
      correct: s.symbol,
      pool: symbolPool
          .where((item) => !_symbolInsideReading(s.reading, item))
          .toList(),
      explanation: '${s.word}（${s.reading}）裡有 ${s.symbol}。',
    );
    add(
      prompt: '「${s.word}」是第幾聲？',
      correct: _toneName(s.reading),
      pool: tones,
      explanation: '${s.word} 是 ${_toneName(s.reading)}（${s.reading}）。',
    );
    if (_isInitial(s.symbol)) {
      add(
        prompt: '「${s.word}」的聲母是？',
        correct: s.symbol,
        pool: symbolPool.where(_isInitial).toList(),
        explanation: '${s.word} 的聲母是 ${s.symbol}。',
      );
    } else {
      add(
        prompt: '本課裡，「${s.word}」要練習的韻母是？',
        correct: s.symbol,
        pool: symbolPool
            .where((item) =>
                !_isInitial(item) && !_symbolInsideReading(s.reading, item))
            .toList(),
        explanation: '${s.word}（${s.reading}）要練習的韻母是 ${s.symbol}。',
      );
    }
  }

  for (final vocab in vocabulary) {
    add(
      prompt: '「${vocab.term}」的意思最接近？',
      correct: vocab.meaning,
      pool: meanings,
      explanation: '${vocab.term}：${vocab.meaning}。',
    );
    if (vocab.example != null && vocab.example!.isNotEmpty) {
      add(
        prompt: '哪一句用到了「${vocab.term}」？',
        correct: vocab.example!,
        pool: [
          ...vocabulary.map((v) => v.example ?? ''),
          '我把書包丟在地上。',
          '今天不要去學校。',
          '這個字不用念。',
        ].where((sentence) => !sentence.contains(vocab.term)).toList(),
        explanation: '例句是：${vocab.example}',
      );
    }
  }

  return questions;
}

/// 首冊要寫的是注音符號；例字只放在說明裡對照發音。
List<WritingGlyph> _writingGlyphs(List<SymbolCue> symbols) {
  final seen = <String>{};
  return [
    for (final symbol in symbols)
      if (seen.add(symbol.symbol))
        WritingGlyph(
          char: symbol.symbol,
          zhuyin: symbol.word,
          meaning: '例字：${symbol.word}（${symbol.reading}）',
          strokes: _strokesOfZhuyin(symbol.symbol),
        ),
  ];
}

int _strokesOfZhuyin(String symbol) {
  var total = 0;
  for (final rune in symbol.runes) {
    final part = String.fromCharCode(rune);
    final strokes = _zhuyinStrokeCounts[part];
    if (strokes == null) {
      throw StateError('缺少注音筆畫數：$part（來自 $symbol）');
    }
    total += strokes;
  }
  if (total == 0) {
    throw StateError('注音符號不可為空');
  }
  return total;
}

/// 教育部《國語注音符號手冊》筆畫數；結合韻為各符相加。
const _zhuyinStrokeCounts = <String, int>{
  'ㄅ': 1,
  'ㄆ': 2,
  'ㄇ': 2,
  'ㄈ': 2,
  'ㄉ': 2,
  'ㄊ': 3,
  'ㄋ': 1,
  'ㄌ': 2,
  'ㄍ': 2,
  'ㄎ': 2,
  'ㄏ': 2,
  'ㄐ': 2,
  'ㄑ': 1,
  'ㄒ': 2,
  'ㄓ': 4,
  'ㄔ': 3,
  'ㄕ': 3,
  'ㄖ': 4,
  'ㄗ': 2,
  'ㄘ': 2,
  'ㄙ': 2,
  'ㄚ': 3,
  'ㄛ': 2,
  'ㄜ': 2,
  'ㄝ': 3,
  'ㄞ': 3,
  'ㄟ': 1,
  'ㄠ': 3,
  'ㄡ': 2,
  'ㄢ': 2,
  'ㄣ': 1,
  'ㄤ': 3,
  'ㄥ': 1,
  'ㄦ': 2,
  'ㄧ': 1,
  'ㄨ': 2,
  'ㄩ': 2,
};
