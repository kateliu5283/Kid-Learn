import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../curriculum/curriculum.dart';
import '../../curriculum/pictures/lesson_pictures.dart';
import '../../models/lesson.dart';
import '../../models/lesson_block.dart';
import '../../services/lesson_content_parser.dart';
import '../../services/lesson_teaching.dart';
import '../../services/read_aloud.dart';
import '../../widgets/kid_button.dart';
import '../../widgets/lesson_teaching_view.dart';
import '../../widgets/vocab_tile.dart';
import '../quiz_screen.dart';

/// 課程學習畫面：一頁一段，讀完再換頁。
class LessonStudyScreen extends StatefulWidget {
  final Lesson lesson;

  const LessonStudyScreen({super.key, required this.lesson});

  @override
  State<LessonStudyScreen> createState() => _LessonStudyScreenState();
}

class _StudyPage {
  final String title;
  final String speak;
  final List<LessonBlock> blocks;
  final List<VocabItem> vocabulary;

  const _StudyPage({
    required this.title,
    required this.speak,
    this.blocks = const [],
    this.vocabulary = const [],
  });
}

class _LessonStudyScreenState extends State<LessonStudyScreen> {
  final FlutterTts _tts = FlutterTts();
  final PageController _pages = PageController();
  bool _speaking = false;
  int _index = 0;
  late final List<_StudyPage> _plan;

  @override
  void initState() {
    super.initState();
    _plan = _buildPages(widget.lesson);
    final english = widget.lesson.subjectId == 'english';
    _tts.setLanguage(english ? 'en-US' : 'zh-TW');
    _tts.setSpeechRate(0.42);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
  }

  @override
  void dispose() {
    _tts.stop();
    _pages.dispose();
    super.dispose();
  }

  Future<void> _speakVocab(VocabItem vocab) async {
    final example = (vocab.example ?? '').trim();
    final text = example.isEmpty ? vocab.term : '${vocab.term}. $example';
    if (_speaking) await _tts.stop();
    if (!mounted) return;
    setState(() => _speaking = true);
    await _tts.speak(text);
  }

  Future<void> _toggleSpeak() async {
    if (_speaking) {
      await _tts.stop();
      setState(() => _speaking = false);
      return;
    }
    setState(() => _speaking = true);
    final page = _plan[_index];
    final text = widget.lesson.subjectId == 'english'
        ? _englishPageSpeech(page)
        : '${page.title}。${page.speak}';
    await _tts.speak(text);
  }

  Future<void> _goTo(int next) async {
    await _tts.stop();
    if (!mounted) return;
    setState(() => _speaking = false);
    await _pages.animateToPage(
      next,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  Future<void> _finish() async {
    await _tts.stop();
    if (!mounted) return;
    final lesson = widget.lesson;
    if (lesson.questions.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => QuizScreen(lesson: lesson),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final subject = subjectById(lesson.subjectId);
    final last = _index >= _plan.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title),
        backgroundColor: subject.color.withValues(alpha: 0.1),
        actions: [
          IconButton(
            icon: Icon(_speaking ? Icons.stop_circle : Icons.volume_up),
            onPressed: _toggleSpeak,
            tooltip: '朗讀這一頁',
          ),
        ],
      ),
      body: Column(
        children: [
          _PageProgress(
            color: subject.color,
            index: _index,
            total: _plan.length,
          ),
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: _plan.length,
              onPageChanged: (i) async {
                await _tts.stop();
                if (!mounted) return;
                setState(() {
                  _index = i;
                  _speaking = false;
                });
              },
              itemBuilder: (context, i) {
                final item = _plan[i];
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SectionTitle(
                          label: item.title,
                          icon: item.title == '看圖'
                              ? Icons.image_rounded
                              : Icons.menu_book_rounded,
                          color: subject.color,
                        ),
                        const SizedBox(height: 10),
                        if (item.blocks.isNotEmpty)
                          LessonTeachingView(
                            lesson: lesson,
                            accent: subject.color,
                            blocks: item.blocks,
                            showSectionLabels: false,
                          ),
                        for (final vocab in item.vocabulary)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: VocabTile(
                              vocab: vocab,
                              color: subject.color,
                              onSpeak: lesson.subjectId == 'english'
                                  ? () => _speakVocab(vocab)
                                  : null,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Row(
                children: [
                  if (_index > 0)
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('上一頁'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => _goTo(_index - 1),
                      ),
                    ),
                  if (_index > 0) const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: KidButton(
                      label: last
                          ? (lesson.questions.isEmpty ? '完成閱讀' : '讀完了，來測驗！')
                          : '下一頁',
                      icon: last
                          ? (lesson.questions.isEmpty
                              ? Icons.done_all
                              : Icons.arrow_forward)
                          : Icons.menu_book_rounded,
                      color: subject.color,
                      expanded: true,
                      onPressed: () {
                        if (last) {
                          _finish();
                        } else {
                          _goTo(_index + 1);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

List<_StudyPage> _buildPages(Lesson lesson) {
  final raw = _readingBlocks(lesson);
  final chunks = _chunkBlocks(raw);
  final covered = raw.map((b) => '${b.title ?? ''}\n${b.text}').join('\n');
  final pages = <_StudyPage>[
    for (final chunk in chunks)
      _StudyPage(
        title: _pageTitle(chunk),
        speak: _speakOf(chunk),
        blocks: chunk,
      ),
  ];

  final extraVocab = LessonTeaching.effectiveVocabulary(lesson)
      .where((vocab) => !covered.contains(vocab.term))
      .toList();
  for (var i = 0; i < extraVocab.length; i += 2) {
    final slice = extraVocab.sublist(i, (i + 2).clamp(0, extraVocab.length));
    pages.add(_StudyPage(
      title: '語詞',
      speak: slice.map((v) => '${v.term}，${v.meaning}').join('。'),
      vocabulary: slice,
    ));
  }

  if (pages.isEmpty) {
    final passage = lesson.content.trim();
    pages.add(_StudyPage(
      title: '課文',
      speak: passage.isEmpty ? lesson.title : passage,
      blocks: [
        LessonBlock(
          kind: LessonBlockKind.paragraph,
          text: passage.isEmpty ? lesson.title : passage,
        ),
      ],
    ));
  }
  return pages;
}

/// 課文頁只留還沒在預習、重點看過的內容。
List<LessonBlock> _readingBlocks(Lesson lesson) {
  final out = <LessonBlock>[];
  var skippingFocus = false;
  for (final block in LessonContentParser.blocksFor(lesson)) {
    if (block.kind == LessonBlockKind.heading) {
      skippingFocus = _isFocusHeading(block.text);
      if (skippingFocus) continue;
    } else if (skippingFocus) {
      continue;
    }
    final kept = _withoutPreviewMaterial(block, lesson);
    if (kept != null) out.add(kept);
  }
  return withLessonPictures(lesson, out);
}

bool _isFocusHeading(String text) {
  final title = text.replaceAll(RegExp(r'[：:]'), '').trim();
  return title == '重點' || title == '重點整理' || title.startsWith('重點整理');
}

LessonBlock? _withoutPreviewMaterial(LessonBlock block, Lesson lesson) {
  if (block.kind == LessonBlockKind.figure) return block;
  if (block.kind == LessonBlockKind.intro) return null;
  if (block.kind == LessonBlockKind.paragraph) {
    final kept = _sentences(block.text)
        .where((sentence) => !_alreadyPreviewed(sentence, lesson))
        .toList();
    if (kept.isEmpty) return null;
    return LessonBlock(
      kind: block.kind,
      text: kept.join(),
      title: block.title,
      leading: block.leading,
      trailing: block.trailing,
      icon: block.icon,
    );
  }
  if (_alreadyPreviewed(block.text, lesson)) return null;
  final title = block.title?.trim() ?? '';
  if (title.isNotEmpty && _alreadyPreviewed(title, lesson)) return null;
  return block;
}

bool _alreadyPreviewed(String text, Lesson lesson) {
  final value = text.trim();
  if (value.isEmpty) return true;
  if (value == lesson.summary.trim()) return true;
  for (final item in [...lesson.objectives, ...lesson.keyPoints]) {
    final point = item.trim();
    if (point.isEmpty) continue;
    if (value == point) return true;
    if (point.length >= 8 && value.contains(point)) return true;
  }
  return false;
}

List<String> _sentences(String text) {
  final parts = text.split(RegExp(r'(?<=[。！？.!?])\s*'));
  final sentences = parts.map((s) => s.trim()).where((s) => s.isNotEmpty);
  if (sentences.isEmpty && text.trim().isNotEmpty) return [text.trim()];
  return sentences.toList();
}

List<List<LessonBlock>> _chunkBlocks(List<LessonBlock> blocks) {
  final pages = <List<LessonBlock>>[];
  var current = <LessonBlock>[];
  var weight = 0;

  void flush() {
    if (current.isEmpty) return;
    pages.add(current);
    current = [];
    weight = 0;
  }

  for (final block in blocks) {
    final cost = _blockCost(block);
    final budget = _pageBudget(current, block);
    if (current.isNotEmpty && weight + cost > budget) {
      final carried = <LessonBlock>[];
      while (current.isNotEmpty && current.last.kind == LessonBlockKind.heading) {
        carried.insert(0, current.removeLast());
      }
      weight -= carried.length;
      if (current.isNotEmpty) flush();
      current = carried;
      weight = carried.length;
    }
    current.add(block);
    weight += cost;
  }
  flush();
  return pages;
}

int _blockCost(LessonBlock block) {
  switch (block.kind) {
    case LessonBlockKind.heading:
    case LessonBlockKind.phonics:
      return 1;
    case LessonBlockKind.intro:
    case LessonBlockKind.paragraph:
      return block.text.trim().length > 60 ? 5 : 2;
    case LessonBlockKind.bullet:
    case LessonBlockKind.example:
    case LessonBlockKind.step:
    case LessonBlockKind.tip:
    case LessonBlockKind.compare:
      return 2;
    case LessonBlockKind.figure:
      return 6;
  }
}

int _pageBudget(List<LessonBlock> current, LessonBlock next) {
  final kinds = <LessonBlockKind>{
    for (final block in current) block.kind,
    next.kind,
  };
  final onlySymbols = kinds.every(
    (kind) => kind == LessonBlockKind.heading || kind == LessonBlockKind.phonics,
  );
  return onlySymbols ? 9 : 6;
}

String _pageTitle(List<LessonBlock> blocks) {
  for (final block in blocks) {
    if (block.kind != LessonBlockKind.heading) continue;
    final text = block.text.trim();
    if (text == '練習課文' || text.startsWith('練習課文')) return '課文';
    if (text.startsWith('生字')) return '生字';
    if (text.startsWith('匯總練習')) return '匯總';
    if (text.startsWith('複習符號') || text.startsWith('本課符號') || text.startsWith('符號')) {
      return text.startsWith('複習') ? '複習' : '符號';
    }
    if (text.startsWith('語詞')) return '語詞';
    if (text.startsWith('練習')) return '練習';
    if (text.isNotEmpty) return text.length > 12 ? text.substring(0, 12) : text;
  }
  if (blocks.any((b) => b.kind == LessonBlockKind.figure)) return '看圖';
  if (blocks.any((b) => b.kind == LessonBlockKind.phonics)) {
    final heading = blocks
        .where((b) => b.kind == LessonBlockKind.heading)
        .map((b) => b.text);
    if (heading.any((t) => t.startsWith('複習符號') || t.startsWith('匯總'))) {
      return '複習';
    }
    if (heading.any((t) => t.startsWith('本課符號'))) return '符號';
    return '符號';
  }
  if (blocks.any((b) => b.kind == LessonBlockKind.step)) return '跟著做';
  if (blocks.any((b) => b.kind == LessonBlockKind.tip)) return '想一想';
  return '課文';
}

String _englishPageSpeech(_StudyPage page) {
  final lines = <String>[];
  for (final block in page.blocks) {
    final spoken = spokenEnglish(
      '${block.title ?? ''} ${block.text} ${block.trailing ?? ''}',
    );
    if (spoken.isNotEmpty) lines.add(spoken);
  }
  for (final vocab in page.vocabulary) {
    lines.add(vocab.term);
    final example = vocab.example?.trim() ?? '';
    if (example.isNotEmpty) lines.add(example);
  }
  if (lines.isNotEmpty) return lines.join('. ');
  final fallback = spokenEnglish(page.speak);
  return fallback.isEmpty ? page.speak : fallback;
}

String _speakOf(List<LessonBlock> blocks) {
  return blocks
      .where((b) => b.kind != LessonBlockKind.heading)
      .map((b) {
        final text = b.text.trim();
        if (b.kind == LessonBlockKind.figure) {
          final title = (b.title ?? '').trim();
          if (title.isEmpty) return text;
          return '$title。$text';
        }
        final lead = (b.leading ?? '').trim();
        if (lead.isEmpty) return text;
        return '$lead，$text';
      })
      .where((line) => line.isNotEmpty)
      .join('。');
}

class _PageProgress extends StatelessWidget {
  final Color color;
  final int index;
  final int total;

  const _PageProgress({
    required this.color,
    required this.index,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: color.withValues(alpha: 0.08),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: Column(
        children: [
          Row(
            children: List.generate(total, (i) {
              final active = i <= index;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: i == total - 1 ? 0 : 4),
                  height: 6,
                  decoration: BoxDecoration(
                    color: active ? color : color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
          Text(
            '第 ${index + 1} / $total 頁',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _SectionTitle({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ],
    );
  }
}

