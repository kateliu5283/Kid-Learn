import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../curriculum/curriculum.dart';
import '../models/lesson.dart';
import '../models/question.dart';
import '../providers/progress_provider.dart';
import '../services/learning_record_sync.dart';
import '../services/learning_records_api.dart'
    show LearningActivityTypes, LearningAnswer;
import '../services/read_aloud.dart';
import '../theme/app_theme.dart';
import '../widgets/kid_button.dart';
import '../widgets/zhuyin_text.dart';

class QuizScreen extends StatefulWidget {
  final Lesson lesson;

  /// 測試用：固定亂數種子，讓抽題可重現。
  final Random? random;

  const QuizScreen({super.key, required this.lesson, this.random});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _revealed = false;
  bool _showResult = false;
  late ConfettiController _confetti;
  final List<int> _selectedIndexes = [];
  final ReadAloud _speech = ReadAloud();
  late List<Question> _questions;

  @override
  void initState() {
    super.initState();
    _questions = _drawSession();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _speech.onChange = () {
      if (mounted) setState(() {});
    };
  }

  List<Question> _drawSession() {
    return sampleLessonQuizQuestions(
      widget.lesson.questions,
      random: widget.random,
    );
  }

  @override
  void dispose() {
    _speech.dispose();
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subject = subjectById(widget.lesson.subjectId);

    if (_showResult) {
      return _buildResultScreen(context, subject.color);
    }

    final question = _questions[_index];
    final total = _questions.length;
    final answered = _revealed;
    final script = listeningScript(question.prompt, question.options);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.lesson.title}（${_index + 1}/$total）'),
        backgroundColor: subject.color.withOpacity(0.1),
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_index + 1) / total,
            backgroundColor: subject.color.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(subject.color),
            minHeight: 6,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: lessonNeedsZhuyin(widget.lesson) ? 180 : 140,
                    ),
                    child: SingleChildScrollView(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '第 ${_index + 1} 題',
                                style: TextStyle(
                                  color: subject.color,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              lessonNeedsZhuyin(widget.lesson)
                                  ? ZhuyinText(
                                      question.prompt,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        height: 1.35,
                                      ),
                                    )
                                  : Text(
                                      question.prompt,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        height: 1.35,
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (script.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => _speech.toggle(
                          id: question.id,
                          text: script,
                          english: true,
                        ),
                        icon: Icon(
                          _speech.activeId == question.id
                              ? Icons.stop_circle
                              : Icons.volume_up_rounded,
                          color: subject.color,
                        ),
                        label: Text(
                          _speech.activeId == question.id ? '停止' : '聽一聽',
                          style: TextStyle(
                            color: subject.color,
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Expanded(
                    child: Column(
                      children: List.generate(question.options.length, (i) {
                        final isCorrect = i == question.correctIndex;
                        final isSelected = _selected == i;
                        Color bgColor = Colors.white;
                        Color borderColor = Colors.grey.shade300;
                        Color textColor = Colors.black87;

                        if (answered) {
                          if (isCorrect) {
                            bgColor = const Color(0xFFE8F5E9);
                            borderColor = AppTheme.successColor;
                          } else if (isSelected) {
                            bgColor = const Color(0xFFFFEBEE);
                            borderColor = AppTheme.errorColor;
                          }
                        } else if (isSelected) {
                          bgColor = subject.color.withOpacity(0.1);
                          borderColor = subject.color;
                          textColor = subject.color;
                        }

                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              bottom: i == question.options.length - 1 ? 0 : 10,
                            ),
                            child: InkWell(
                              key: ValueKey('quiz-option-$i'),
                              borderRadius: BorderRadius.circular(20),
                              onTap: answered
                                  ? null
                                  : () => setState(() => _selected = i),
                              child: Container(
                                alignment: Alignment.centerLeft,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  color: bgColor,
                                  borderRadius: BorderRadius.circular(20),
                                  border:
                                      Border.all(color: borderColor, width: 2),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: borderColor,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        String.fromCharCode(65 + i),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: lessonNeedsZhuyin(widget.lesson)
                                          ? ZhuyinText(
                                              question.options[i],
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w700,
                                                height: 1.15,
                                                color: textColor,
                                              ),
                                            )
                                          : Text(
                                              question.options[i],
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w700,
                                                height: 1.3,
                                                color: textColor,
                                              ),
                                            ),
                                    ),
                                    if (answered && isCorrect)
                                      const Icon(Icons.check_circle,
                                          color: AppTheme.successColor,
                                          size: 28),
                                    if (answered && isSelected && !isCorrect)
                                      const Icon(Icons.cancel,
                                          color: AppTheme.errorColor, size: 28),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  if (answered && question.explanation != null) ...[
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 76),
                      child: SingleChildScrollView(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8E1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.lightbulb,
                                  color: Colors.amber, size: 22),
                              const SizedBox(width: 8),
                              Expanded(
                                child: lessonNeedsZhuyin(widget.lesson)
                                    ? ZhuyinText(
                                        question.explanation!,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                      )
                                    : Text(
                                        question.explanation!,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: KidButton(
              expanded: true,
              color: subject.color,
              icon: answered ? Icons.arrow_forward : Icons.check,
              label: answered
                  ? (_index + 1 == total ? '看結果' : '下一題')
                  : '確認答案',
              onPressed: _selected == null
                  ? null
                  : () {
                      if (!answered) {
                        setState(() {
                          if (question.isCorrect(_selected!)) _score++;
                          _selectedIndexes.add(_selected!);
                          _revealed = true;
                        });
                      } else {
                        _speech.stop();
                        if (_index + 1 == total) {
                          _finish();
                        } else {
                          setState(() {
                            _index++;
                            _selected = null;
                            _revealed = false;
                          });
                        }
                      }
                    },
            ),
          ),
        ],
      ),
    );
  }

  void _finish() async {
    final total = _questions.length;
    await context.read<ProgressProvider>().setLessonResult(
          lessonId: widget.lesson.id,
          score: _score,
          total: total,
        );
    if (!mounted) return;
    final answers = <LearningAnswer>[];
    for (var i = 0; i < _questions.length; i++) {
      if (i >= _selectedIndexes.length) break;
      answers.add(LearningAnswer(
        questionCode: _questions[i].id,
        selectedIndex: _selectedIndexes[i],
      ));
    }
    await LearningRecordSync.trySubmit(
      context,
      activityType: LearningActivityTypes.lessonQuiz,
      contextKey: widget.lesson.id,
      title: widget.lesson.title,
      correctCount: _score,
      questionCount: total,
      answers: answers,
    );
    if (!mounted) return;
    setState(() => _showResult = true);
    _confetti.play();
  }

  Widget _buildResultScreen(BuildContext context, Color color) {
    final total = _questions.length;
    final ratio = total == 0 ? 0 : _score / total;
    final stars = ratio >= 0.9
        ? 3
        : ratio >= 0.7
            ? 2
            : ratio >= 0.5
                ? 1
                : 0;

    return Scaffold(
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      stars >= 2 ? '太棒了！🎉' : '再接再厲！💪',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(
                              3,
                              (i) => Icon(
                                i < stars ? Icons.star : Icons.star_border,
                                size: 56,
                                color: i < stars
                                    ? Colors.amber
                                    : Colors.grey.shade400,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '$_score / $total',
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '正確率 ${(ratio * 100).round()}%',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _questions = _drawSession();
                                _index = 0;
                                _score = 0;
                                _selected = null;
                                _revealed = false;
                                _showResult = false;
                                _selectedIndexes.clear();
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: const Text('再試一次'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: KidButton(
                            label: '完成',
                            icon: Icons.home,
                            color: color,
                            expanded: true,
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 30,
            maxBlastForce: 20,
            gravity: 0.3,
          ),
        ],
      ),
    );
  }
}
