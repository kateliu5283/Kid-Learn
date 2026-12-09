import 'package:flutter/material.dart';
import '../../curriculum/chinese/primer/zhuyin_key_visuals.dart';
import '../../curriculum/curriculum.dart';
import '../../models/lesson.dart';
import '../../services/lesson_content_quality.dart';
import '../../services/lesson_teaching.dart';
import '../../services/read_aloud.dart';
import '../../widgets/kid_button.dart';
import '../../widgets/vocab_tile.dart';
import '../../widgets/zhuyin_key_points.dart';
import 'lesson_study_screen.dart';

/// 預習畫面：介紹課程內容、重點、關鍵字詞，幫助學習前建立預期。
class PreviewScreen extends StatefulWidget {
  final Lesson lesson;

  const PreviewScreen({super.key, required this.lesson});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  int _currentStep = 0;
  final ReadAloud _speech = ReadAloud();

  @override
  void initState() {
    super.initState();
    _speech.onChange = () {
      if (mounted) setState(() {});
    };
  }

  @override
  void dispose() {
    _speech.dispose();
    super.dispose();
  }

  List<String> get _objectives =>
      LessonContentQuality.filterObjectives(widget.lesson.objectives);

  List<String> get _keyPoints =>
      LessonTeaching.effectiveKeyPoints(widget.lesson);

  @override
  Widget build(BuildContext context) {
    final subject = subjectById(widget.lesson.subjectId);
    final steps = <_Step>[
      _Step(
        title: '預習',
        icon: Icons.flag_rounded,
        builder: () => _buildGoal(subject.color),
      ),
      if (_keyPoints.isNotEmpty)
        _Step(
          title: '重點',
          icon: Icons.star_rounded,
          builder: () => _buildKeyPoints(subject.color),
        ),
      if (LessonTeaching.showsVocabulary(widget.lesson) &&
          LessonTeaching.effectiveVocabulary(widget.lesson).isNotEmpty)
        _Step(
          title: '重要字詞',
          icon: Icons.menu_book_rounded,
          builder: () => _buildVocabulary(subject.color),
        ),
    ];

    final current = steps[_currentStep];

    return Scaffold(
      appBar: AppBar(
        title: const Text('預習'),
        backgroundColor: subject.color.withValues(alpha: 0.12),
      ),
      body: Column(
        children: [
          _buildStepHeader(subject.color, steps),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(current.icon, color: subject.color, size: 26),
                      const SizedBox(width: 8),
                      Text(
                        current.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  current.builder(),
                ],
              ),
            ),
          ),
          _buildFooter(subject.color, steps.length),
        ],
      ),
    );
  }

  Widget _buildGoal(Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StartHint(),
        const SizedBox(height: 14),
        _LessonCoverCard(lesson: widget.lesson),
        if (_objectives.isNotEmpty) ...[
          const SizedBox(height: 16),
          ..._objectives.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _PreviewPointCard(
                text: text,
                color: color,
                icon: Icons.check_rounded,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildKeyPoints(Color color) {
    final visual = ZhuyinKeyVisual.tryFromLesson(widget.lesson);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StartHint(),
        const SizedBox(height: 14),
        if (visual != null && !visual.isEmpty)
          ZhuyinKeyPointsView(
            accent: color,
            visual: visual,
          )
        else
          ..._keyPoints.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _PreviewPointCard(
                text: text,
                color: color,
                icon: Icons.star_rounded,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildStepHeader(Color color, List<_Step> steps) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
      color: color.withValues(alpha: 0.08),
      child: Row(
        children: List.generate(steps.length, (i) {
          final active = i <= _currentStep;
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: i == steps.length - 1 ? 0 : 6),
              height: 6,
              decoration: BoxDecoration(
                color: active ? color : color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildVocabulary(Color color) {
    final words = LessonTeaching.effectiveVocabulary(widget.lesson);
    final english = widget.lesson.subjectId == 'english';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StartHint(),
        const SizedBox(height: 14),
        for (final vocab in words)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: VocabTile(
              vocab: vocab,
              color: color,
              speaking: _speech.activeId == vocab.term,
              onSpeak: english
                  ? () {
                      final example = (vocab.example ?? '').trim();
                      final text = example.isEmpty
                          ? vocab.term
                          : '${vocab.term}. $example';
                      _speech.toggle(
                        id: vocab.term,
                        text: text,
                        english: true,
                      );
                    }
                  : null,
            ),
          ),
      ],
    );
  }

  Widget _buildFooter(Color color, int total) {
    final isLast = _currentStep >= total - 1;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            if (_currentStep > 0)
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('上一步'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => setState(() => _currentStep--),
                ),
              ),
            if (_currentStep > 0) const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: KidButton(
                label: isLast ? '開始學習' : '下一步',
                icon: isLast ? Icons.play_arrow_rounded : Icons.arrow_forward,
                color: color,
                expanded: true,
                onPressed: () {
                  _speech.stop();
                  if (isLast) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) =>
                            LessonStudyScreen(lesson: widget.lesson),
                      ),
                    );
                  } else {
                    setState(() => _currentStep++);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step {
  final String title;
  final IconData icon;
  final Widget Function() builder;

  _Step({required this.title, required this.icon, required this.builder});
}

class _StartHint extends StatelessWidget {
  const _StartHint();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFE082)),
      ),
      child: const Row(
        children: [
          Icon(Icons.touch_app_rounded, color: Color(0xFFF9A825), size: 28),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              '一次看一點就好。看完按下面的大按鈕繼續。',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewPointCard extends StatelessWidget {
  final String text;
  final Color color;
  final IconData icon;

  const _PreviewPointCard({
    required this.text,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 預習時用的課程封面卡片
class _LessonCoverCard extends StatelessWidget {
  final Lesson lesson;
  const _LessonCoverCard({required this.lesson});

  @override
  Widget build(BuildContext context) {
    final subject = subjectById(lesson.subjectId);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [subject.color, subject.color.withValues(alpha: 0.75)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(subject.icon, color: Colors.white, size: 22),
              const SizedBox(width: 6),
              Text(
                '${subject.name} · ${lesson.grade} 年級',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            lesson.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            lesson.summary,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.95),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.schedule, color: Colors.white, size: 14),
              const SizedBox(width: 4),
              Text(
                '約 ${lesson.estimatedMinutes} 分鐘',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              const SizedBox(width: 14),
              const Icon(Icons.quiz, color: Colors.white, size: 14),
              const SizedBox(width: 4),
              Text(
                '${lessonQuizSessionSize(lesson.questions.length)} 題',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
