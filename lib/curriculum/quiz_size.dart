import '../models/lesson.dart';
import '../models/question.dart';

/// 每課題目少於 20 題時，依該課字詞、重點與課文補上選擇題。
/// 已經有 20 題以上的版本課維持原題，避免超過既有的 24 題上限。
Lesson withAtLeast20Questions(Lesson lesson) {
  final missingExplanation = lesson.questions.any(
    (q) => (q.explanation ?? '').trim().isEmpty,
  );
  if (lesson.questions.length >= 20 && !missingExplanation) return lesson;

  final base = [for (final q in lesson.questions) _withExplanation(q)];
  if (base.length >= 20) {
    return _copy(lesson, base);
  }

  final prompts = base.map((q) => q.prompt).toSet();
  final ids = base.map((q) => q.id).toSet();
  final extra = <Question>[];
  final wrongs = _wrongsFor(lesson.subjectId);
  final frames = <_Truth>[
    ..._discriminatingTruths(lesson),
    ..._fallbackFrames(lesson),
  ];
  var seq = 0;
  var guard = 0;
  while (base.length + extra.length < 20 && guard < frames.length) {
    guard++;
    final truth = frames[seq];
    seq++;
    final prompt = truth.prompt;
    if (!prompts.add(prompt)) continue;
    final built = _options(
      truth.correct,
      truth.distractors,
      wrongs,
      seed: lesson.id.hashCode + seq,
    );
    if (built == null) continue;
    final id = _freshId(lesson.id, ids, base.length + extra.length + 1);
    extra.add(
      Question(
        id: id,
        type: QuestionType.multipleChoice,
        prompt: prompt,
        options: built.items,
        correctIndex: built.correctIndex,
        explanation: truth.explanation,
      ),
    );
  }
  if (base.length + extra.length < 20) {
    throw StateError('${lesson.id} 只能湊到 ${base.length + extra.length} 題');
  }
  return _copy(lesson, [...base, ...extra]);
}

String _stem(String title, _Truth truth, int index, int style) {
  final n = index + 1;
  switch (style) {
    case 0:
      return truth.prompt;
    case 1:
      return '「$title」第 $n 點，哪一項才寫對？';
    case 2:
      return '跟家人說「$title」時，第 $n 點可以怎麼講？';
    case 3:
      return '複習「$title」的第 $n 點，要選哪一句？';
    case 4:
      return '「$title」練習 $n：哪一個說法符合本課？';
    default:
      return '學完「$title」，第 $n 點應該記住什麼？';
  }
}

Lesson _copy(Lesson lesson, List<Question> questions) {
  return Lesson(
    id: lesson.id,
    subjectId: lesson.subjectId,
    grade: lesson.grade,
    title: lesson.title,
    summary: lesson.summary,
    content: lesson.content,
    questions: questions,
    estimatedMinutes: lesson.estimatedMinutes,
    track: lesson.track,
    semester: lesson.semester,
    unit: lesson.unit,
    objectives: lesson.objectives,
    keyPoints: lesson.keyPoints,
    vocabulary: lesson.vocabulary,
    teachingBlocks: lesson.teachingBlocks,
    publisher: lesson.publisher,
    part: lesson.part,
    unitLabel: lesson.unitLabel,
    writingPractice: lesson.writingPractice,
  );
}

Question _withExplanation(Question q) {
  if ((q.explanation ?? '').trim().isNotEmpty) return q;
  final answer = (q.correctIndex >= 0 && q.correctIndex < q.options.length)
      ? q.options[q.correctIndex]
      : q.prompt;
  return Question(
    id: q.id,
    type: q.type,
    prompt: q.prompt,
    options: q.options,
    correctIndex: q.correctIndex,
    explanation: '正確是「$answer」。',
    imageAsset: q.imageAsset,
  );
}

class _Truth {
  const _Truth(
    this.prompt,
    this.correct,
    this.explanation, {
    this.distractors = const [],
  });
  final String prompt;
  final String correct;
  final String explanation;

  /// 同一課的其他概念。夠三個時不再拿「只要猜題目就好」這種空話來湊。
  final List<String> distractors;
}

List<_Truth> _discriminatingTruths(Lesson lesson) {
  final out = <_Truth>[];
  final seen = <String>{};
  final vocab = lesson.vocabulary.where((v) => v.term.trim().isNotEmpty).toList();
  final bullets = [
    for (final block in lesson.teachingBlocks)
      if (block.title != null &&
          block.title!.trim().isNotEmpty &&
          block.text.trim().isNotEmpty)
        block,
  ];

  void add({
    required String prompt,
    required String correct,
    required String explanation,
    required List<String> distractors,
    String? avoid,
  }) {
    final answer = _clip(correct);
    final text = prompt.trim();
    if (answer.isEmpty || text.isEmpty || !seen.add(text)) return;
    final pool = <String>[];
    for (final raw in distractors) {
      final item = _clip(raw);
      if (!_canDistract(item, answer, avoid: avoid)) continue;
      if (pool.contains(item)) continue;
      pool.add(item);
    }
    if (pool.length < 3) return;
    out.add(_Truth(text, answer, explanation, distractors: pool));
  }

  for (final item in vocab) {
    final term = item.term.trim();
    final others = vocab.where((v) => v.term.trim() != term).toList();
    final meanings = others.map((v) => v.meaning).toList();
    final examples = others.map((v) => v.example ?? '').toList();
    add(
      prompt: '「$term」的意思最接近？',
      correct: item.meaning,
      explanation: '「$term」是${item.meaning}。',
      avoid: term,
      distractors: [
        ...meanings,
        ...lesson.keyPoints,
        ...examples,
      ],
    );
    add(
      prompt: '在「${lesson.title}」裡，「$term」是指？',
      correct: item.meaning,
      explanation: '「$term」是${item.meaning}。',
      avoid: term,
      distractors: [
        ...lesson.keyPoints,
        ...meanings,
        ...examples,
      ],
    );
    add(
      prompt: '「${_clip(item.meaning)}」最接近哪一個詞？',
      correct: term,
      explanation: '「$term」是${item.meaning}。',
      distractors: [
        ...others.map((v) => v.term),
        ...lesson.keyPoints,
      ],
    );
    final example = (item.example ?? '').trim();
    if (example.contains(term)) {
      add(
        prompt: '哪一句用到「$term」？',
        correct: example,
        explanation: '例句是：$example',
        avoid: term,
        distractors: [
          ...examples,
          ...lesson.keyPoints,
          ...meanings,
        ],
      );
    }
  }

  for (final block in bullets) {
    final title = block.title!.trim();
    add(
      prompt: '「$title」在「${lesson.title}」主要是指？',
      correct: block.text,
      explanation: '「$title」：${block.text}',
      avoid: title,
      distractors: [
        for (final other in bullets)
          if (other.title!.trim() != title) other.text,
        for (final item in vocab)
          if (item.term.trim() != title) item.meaning,
        ...lesson.keyPoints,
      ],
    );
  }

  return out;
}

bool _canDistract(String item, String answer, {String? avoid}) {
  if (item.isEmpty || item == answer) return false;
  if (avoid != null && avoid.isNotEmpty && item.contains(avoid)) return false;
  if (answer.length >= 2 && item.contains(answer)) return false;
  if (item.length >= 4 && answer.contains(item)) return false;
  return true;
}

List<_Truth> _fallbackFrames(Lesson lesson) {
  final truths = _truths(lesson);
  return [
    for (var style = 0; style < 6; style++)
      for (var i = 0; i < truths.length; i++)
        _Truth(
          _stem(lesson.title, truths[i], i, style),
          truths[i].correct,
          truths[i].explanation,
        ),
  ];
}

class _BuiltOptions {
  const _BuiltOptions(this.items, this.correctIndex);
  final List<String> items;
  final int correctIndex;
}

List<_Truth> _truths(Lesson lesson) {
  final out = <_Truth>[];
  final prompts = <String>{};

  void add(String prompt, String correct, String explanation) {
    final answer = _clip(correct);
    final text = prompt.trim();
    if (answer.isEmpty || text.isEmpty || !prompts.add(text)) return;
    final why = explanation.trim().isEmpty
        ? '這是「${lesson.title}」的內容。'
        : explanation.trim();
    out.add(_Truth(text, answer, why));
  }

  for (var i = 0; i < lesson.vocabulary.length; i++) {
    final vocab = lesson.vocabulary[i];
    final term = vocab.term.trim();
    if (term.isEmpty) continue;
    add(
      '「${lesson.title}」：「$term」的意思是？',
      vocab.meaning,
      '「$term」是${vocab.meaning}。',
    );
    final example = (vocab.example ?? '').trim();
    if (example.contains(term)) {
      add(
        '「${lesson.title}」：哪一句用到「$term」？',
        example,
        '例句是：$example',
      );
    }
  }
  for (var i = 0; i < lesson.keyPoints.length; i++) {
    add(
      '「${lesson.title}」要記住的重點 ${i + 1} 是？',
      lesson.keyPoints[i],
      '這是本課第 ${i + 1} 個重點。',
    );
  }
  for (var i = 0; i < lesson.objectives.length; i++) {
    add(
      '「${lesson.title}」的學習目標 ${i + 1} 是？',
      lesson.objectives[i],
      '這是本課的學習目標。',
    );
  }
  final summary = lesson.summary.trim();
  if (summary.isNotEmpty) {
    add('「${lesson.title}」這一課主要在做什麼？', summary, summary);
  }
  var sentenceNo = 0;
  for (final raw in lesson.content.split(RegExp(r'[。！？\n]'))) {
    if (_skipLine(raw)) continue;
    sentenceNo++;
    add(
      '「${lesson.title}」課文第 $sentenceNo 句，哪一項有出現？',
      raw,
      '這句出現在「${lesson.title}」。',
    );
    if (sentenceNo >= 8) break;
  }
  if (out.isEmpty) {
    add('這題在複習哪一課？', lesson.title, '這一課是「${lesson.title}」。');
  }
  return out;
}

bool _skipLine(String raw) {
  final line = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (line.length < 8 || line.length > 80) return true;
  const heads = ['重點', '練習', '跟著做', '想一想', '重點整理'];
  for (final head in heads) {
    if (line.startsWith(head)) return true;
  }
  return false;
}

String _clip(String raw) {
  final text = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (text.length <= 42) return text;
  return '${text.substring(0, 41)}…';
}

const _fallbackWrongs = [
  '這句和本課無關',
  '跳過不讀也能學會',
  '只要猜題目就好',
  '把課文全部倒過來念',
];

const _wrongs = <String, List<String>>{
  'chinese': [
    '生字不用看筆畫',
    '閱讀時跳過每一段',
    '標點可以全部省略',
    '朗讀時每個字都讀成同一個音',
    '抄別人的句子而且自己不讀',
    '把課文標題當成唯一答案',
  ],
  'math': [
    '先把答案乘以 0',
    '單位可以忽略',
    '加法改成除法也不影響',
    '不看題目直接選最長的數字',
    '進位一律寫成 0',
    '把大於看成小於',
  ],
  'english': [
    '只背中文、完全不開口',
    '把問句當成答句',
    '聽到不會的字就跳過整課',
    '用很大聲嚇別人',
    '把英文單字全部讀成同一個音',
    '不要看例句',
  ],
  'science': [
    '用眼睛直視太陽',
    '觀察結果可以自己編',
    '一次改變很多條件再猜原因',
    '不記錄也直接下結論',
    '磁鐵拿去貼磁卡',
    '不認識的果實先吃吃看',
  ],
  'social': [
    '沒有出處的說法就當成事實',
    '公共場所可以插隊',
    '不同看法都不用尊重',
    '地圖上的方向可以隨便對調',
    '規則只對別人有效',
    '破壞公物沒有關係',
  ],
  'life': [
    '遇到危險自己硬做',
    '生氣時先罵人',
    '同學難過時取笑他',
    '不舒服也不告訴大人',
    '過馬路不用看左右',
    '約定可以不遵守',
  ],
};

List<String> _wrongsFor(String subjectId) {
  return [..._wrongs[subjectId] ?? _wrongs['life']!, ..._fallbackWrongs];
}

_BuiltOptions? _options(
  String correct,
  List<String> preferred,
  List<String> fallback, {
  required int seed,
}) {
  final answer = correct.trim();
  if (answer.isEmpty) return null;
  final wrongs = <String>[];
  void take(List<String> source, {required bool allow}) {
    if (!allow) return;
    for (final raw in source) {
      final item = _clip(raw);
      if (!_canDistract(item, answer) || wrongs.contains(item)) continue;
      wrongs.add(item);
    }
  }

  take(preferred, allow: true);
  take(fallback, allow: wrongs.length < 3);
  if (wrongs.length < 3) return null;
  var state = seed.abs() & 0x7fffffff;
  int next(int max) {
    state = (state * 1103515245 + 12345) & 0x7fffffff;
    return state % max;
  }

  final picked = <String>[];
  final bag = [...wrongs];
  while (picked.length < 3 && bag.isNotEmpty) {
    picked.add(bag.removeAt(next(bag.length)));
  }
  final items = [answer, ...picked];
  for (var i = items.length - 1; i > 0; i--) {
    final j = next(i + 1);
    final tmp = items[i];
    items[i] = items[j];
    items[j] = tmp;
  }
  return _BuiltOptions(items, items.indexOf(answer));
}

String _freshId(String prefix, Set<String> used, int n) {
  var id = '$prefix-extra${n.toString().padLeft(2, '0')}';
  var salt = n;
  while (!used.add(id)) {
    salt++;
    id = '$prefix-extra${salt.toString().padLeft(2, '0')}';
  }
  return id;
}
