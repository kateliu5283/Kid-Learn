import '../../../models/lesson.dart';
import '../../../models/lesson_block.dart';
import 'primer_builder.dart';

/// 拼合示範：聲母＋韻母＝例字。
class ZhuyinBlendExample {
  final String initial;
  final String finalSound;
  final String word;

  const ZhuyinBlendExample({
    required this.initial,
    required this.finalSound,
    required this.word,
  });

  String get label => '$initial＋$finalSound＝$word';
}

/// 首冊「重點」圖文資料：聲母／韻母符號列＋可選拼合。
class ZhuyinKeyVisual {
  final List<String> initials;
  final List<String> finals;
  final ZhuyinBlendExample? blend;
  final List<String> extraPoints;

  const ZhuyinKeyVisual({
    required this.initials,
    required this.finals,
    this.blend,
    this.extraPoints = const [],
  });

  bool get hasGroups => initials.isNotEmpty || finals.isNotEmpty;

  bool get isEmpty => !hasGroups && blend == null && extraPoints.isEmpty;

  /// 從首冊 phonics 區塊與 keyPoints 組出圖文重點；非首冊或不含符號則回 null。
  static ZhuyinKeyVisual? tryFromLesson(Lesson lesson) {
    if (lesson.subjectId != 'chinese' || lesson.grade != 1) return null;
    if (lesson.part != TextbookPart.primer) return null;

    final symbols = symbolsFromTeachingBlocks(lesson.teachingBlocks);
    if (symbols.isEmpty) return null;

    return fromSymbols(symbols, keyPoints: lesson.keyPoints);
  }

  static ZhuyinKeyVisual fromSymbols(
    List<SymbolCue> symbols, {
    List<String> keyPoints = const [],
  }) {
    final initials = <String>[];
    final finals = <String>[];
    final seenI = <String>{};
    final seenF = <String>{};

    for (final cue in symbols) {
      final symbol = cue.symbol.trim();
      if (symbol.isEmpty) continue;
      if (isZhuyinInitial(symbol)) {
        if (seenI.add(symbol)) initials.add(symbol);
      } else {
        if (seenF.add(symbol)) finals.add(symbol);
      }
    }

    final blend = findBlendExample(symbols);
    final extra = [
      for (final point in keyPoints)
        if (!_replacedByVisual(point, blend: blend)) point.trim(),
    ].where((p) => p.isNotEmpty).toList();

    return ZhuyinKeyVisual(
      initials: initials,
      finals: finals,
      blend: blend,
      extraPoints: extra,
    );
  }
}

/// 從 teachingBlocks 的 phonics 還原 SymbolCue。
List<SymbolCue> symbolsFromTeachingBlocks(List<LessonBlock> blocks) {
  final out = <SymbolCue>[];
  for (final block in blocks) {
    if (block.kind != LessonBlockKind.phonics) continue;
    final symbol = (block.leading ?? '').trim();
    if (symbol.isEmpty) continue;
    final lines = block.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final word = lines.isNotEmpty ? lines.first : '';
    final reading = lines.length > 1 ? lines[1] : word;
    out.add(SymbolCue(symbol, word, reading));
  }
  return out;
}

/// 從本課符號挑一組「聲母＋韻母＝例字」示範。
ZhuyinBlendExample? findBlendExample(List<SymbolCue> symbols) {
  final initialSet = <String>{
    for (final cue in symbols)
      if (isZhuyinInitial(cue.symbol.trim())) cue.symbol.trim(),
  };
  if (initialSet.isEmpty) return null;

  // 優先：韻母卡的例字讀音＝本課聲母＋本課韻母（如 ㄠ／貓／ㄇㄠ）。
  for (final cue in symbols) {
    final finalSound = cue.symbol.trim();
    if (finalSound.isEmpty || isZhuyinInitial(finalSound)) continue;
    final bare = bareZhuyinReading(cue.reading);
    for (final initial in initialSet) {
      if (bare == '$initial$finalSound') {
        final word = cue.word.trim();
        if (word.isEmpty) continue;
        return ZhuyinBlendExample(
          initial: initial,
          finalSound: finalSound,
          word: word,
        );
      }
    }
  }

  // 次選：聲母卡的例字讀音以該聲母開頭，且剩餘段是本課韻母。
  final finalSet = <String>{
    for (final cue in symbols)
      if (!isZhuyinInitial(cue.symbol.trim()) && cue.symbol.trim().isNotEmpty)
        cue.symbol.trim(),
  };
  for (final cue in symbols) {
    final initial = cue.symbol.trim();
    if (!isZhuyinInitial(initial)) continue;
    final bare = bareZhuyinReading(cue.reading);
    if (!bare.startsWith(initial) || bare == initial) continue;
    final rest = bare.substring(initial.length);
    if (!finalSet.contains(rest)) continue;
    final word = cue.word.trim();
    if (word.isEmpty) continue;
    return ZhuyinBlendExample(
      initial: initial,
      finalSound: rest,
      word: word,
    );
  }

  return null;
}

bool _replacedByVisual(String text, {ZhuyinBlendExample? blend}) {
  final t = text.replaceAll(RegExp(r'\s+'), '');
  if (t.isEmpty) return true;

  // 「ㄅㄆㄇㄉ是這一課的聲母，ㄧ和ㄠ是韻母」這類分類句改由圖示呈現。
  if (t.contains('聲母') &&
      t.contains('韻母') &&
      !t.contains('翹') &&
      !t.contains('平舌') &&
      !t.contains('介音') &&
      !t.contains('結合')) {
    return true;
  }

  if (t.contains('拼讀順序') || t.contains('先找聲母再找韻母')) {
    return true;
  }

  if (blend != null) {
    final compact = blend.label.replaceAll(' ', '');
    if (t.contains(compact) ||
        (t.contains(blend.word) &&
            t.contains(blend.initial) &&
            t.contains(blend.finalSound) &&
            (t.contains('＋') || t.contains('+')))) {
      return true;
    }
  }

  if (RegExp(r'[ㄅ-ㄩ].*[＋+].*[ㄅ-ㄩ]').hasMatch(t) &&
      (t.contains('音是') || t.contains('＝') || t.contains('='))) {
    return true;
  }

  return false;
}
