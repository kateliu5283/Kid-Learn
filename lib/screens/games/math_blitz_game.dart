import 'dart:async';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../../curriculum/catalog.dart';
import '../../curriculum/math/division_progress.dart';
import '../../providers/progress_provider.dart';
import '../../services/learning_record_sync.dart';
import '../../services/learning_records_api.dart' show LearningActivityTypes;

enum _MathMode {
  add('加法', Icons.add),
  sub('減法', Icons.remove),
  mul('乘法', Icons.close),
  mixed('綜合', Icons.shuffle);

  final String label;
  final IconData icon;
  const _MathMode(this.label, this.icon);
}

const _gradeLabels = ['', '一年級', '二年級', '三年級', '四年級', '五年級', '六年級'];

int _playGrade(int grade) {
  if (grade < 1) return 1;
  if (grade > 6) return 6;
  return grade;
}

String _gradeLabel(int grade) => _gradeLabels[_playGrade(grade)];

class MathBlitzSetupScreen extends StatefulWidget {
  const MathBlitzSetupScreen({super.key});

  @override
  State<MathBlitzSetupScreen> createState() => _MathBlitzSetupScreenState();
}

class _MathBlitzSetupScreenState extends State<MathBlitzSetupScreen> {
  _MathMode _mode = _MathMode.add;

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFFFA726);
    final progress = context.watch<ProgressProvider>();
    final grade = _playGrade(progress.profile.grade);
    final includeDivision = hasReachedDivision(
      lessons: kLessons,
      grade: grade,
      hasStudied: (lessonId) {
        final record = progress.progressOf(lessonId);
        return record.completed || record.lastStudiedAt != null;
      },
    );
    return Scaffold(
      appBar: AppBar(title: const Text('數學快閃')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFA726), Color(0xFFFFD54F)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer, color: Colors.white, size: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '依${_gradeLabel(grade)}出題\n60 秒內，答對越多題越厲害！',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('運算類型',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _MathMode.values
                  .map((m) => _choice(
                        label: m.label,
                        icon: m.icon,
                        selected: _mode == m,
                        color: orange,
                        onTap: () => setState(() => _mode = m),
                      ))
                  .toList(),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: orange),
                icon: const Icon(Icons.play_arrow_rounded, size: 26),
                label: const Text('開始挑戰'),
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => MathBlitzGame(
                        mode: _mode,
                        grade: grade,
                        includeDivision: includeDivision,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _choice({
    required String label,
    IconData? icon,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? color : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon,
                  size: 16, color: selected ? Colors.white : Colors.black54),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MathBlitzGame extends StatefulWidget {
  final _MathMode mode;
  final int grade;
  final bool includeDivision;
  const MathBlitzGame({
    super.key,
    required this.mode,
    required this.grade,
    this.includeDivision = false,
  });

  @override
  State<MathBlitzGame> createState() => _MathBlitzGameState();
}

class _MathBlitzGameState extends State<MathBlitzGame> {
  final _rand = Random();
  int _remaining = 60;
  int _score = 0;
  int _wrong = 0;
  int _combo = 0;
  int _bestCombo = 0;
  Timer? _timer;
  late _Problem _problem;
  int? _selected;
  bool _done = false;
  late ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _problem = _nextProblem();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_remaining > 0) {
          _remaining--;
          if (_remaining == 0) _finish();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _confetti.dispose();
    super.dispose();
  }

  int get _grade => _playGrade(widget.grade);

  int _between(int minValue, int maxValue) {
    final low = min(minValue, maxValue);
    final high = max(minValue, maxValue);
    return low + _rand.nextInt(high - low + 1);
  }

  _Problem _nextProblem() {
    final grade = _grade;
    final mode = _resolvedMode(grade);
    late int a;
    late int b;
    late String op;
    late int ans;

    if (mode == null) {
      final divisor = _between(2, 9);
      final quotient = switch (grade) {
        <= 2 => _between(2, 9),
        3 => _between(2, 9),
        4 => _between(2, 12),
        5 => _between(4, 20),
        _ => _between(6, 30),
      };
      a = divisor * quotient;
      b = divisor;
      op = '÷';
      ans = quotient;
    } else {
      switch (mode) {
        case _MathMode.add:
          (a, b) = _addends(grade);
          op = '+';
          ans = a + b;
          break;
        case _MathMode.sub:
          (a, b) = _subtraction(grade);
          op = '−';
          ans = a - b;
          break;
        case _MathMode.mul:
          (a, b) = _factors(grade);
          op = '×';
          ans = a * b;
          break;
        case _MathMode.mixed:
          a = 1;
          b = 1;
          op = '+';
          ans = 2;
          break;
      }
    }

    final options = <int>{ans};
    while (options.length < 4) {
      final delta = _rand.nextInt(ans > 30 ? 20 : 10) + 1;
      final candidate = _rand.nextBool() ? ans + delta : max(0, ans - delta);
      options.add(candidate);
    }
    final optionList = options.toList()..shuffle(_rand);
    return _Problem(
      expr: '$a $op $b',
      answer: ans,
      options: optionList,
    );
  }

  /// 綜合模式依年級決定會出現的運算。回傳 null 代表這題改出除法。
  _MathMode? _resolvedMode(int grade) {
    if (widget.mode != _MathMode.mixed) return widget.mode;
    if (widget.includeDivision && _rand.nextInt(4) == 0) return null;
    final pool = [
      _MathMode.add,
      _MathMode.sub,
      if (grade >= 2) _MathMode.mul,
    ];
    return pool[_rand.nextInt(pool.length)];
  }

  (int, int) _addends(int grade) {
    switch (grade) {
      case 1:
        return (_between(1, 9), _between(1, 9));
      case 2:
        final a = _between(1, 70);
        return (a, _between(1, min(50, 100 - a)));
      case 3:
        return (_between(10, 80), _between(10, 60));
      case 4:
        return (_between(15, 99), _between(15, 99));
      case 5:
        return (_between(40, 200), _between(15, 99));
      default:
        return (_between(100, 500), _between(20, 180));
    }
  }

  (int, int) _subtraction(int grade) {
    switch (grade) {
      case 1:
        final a = _between(2, 10);
        return (a, _between(1, a));
      case 2:
        final a = _between(10, 100);
        return (a, _between(1, a));
      case 3:
        final a = _between(20, 100);
        return (a, _between(1, a));
      case 4:
        final a = _between(20, 200);
        return (a, _between(10, a));
      case 5:
        final a = _between(50, 400);
        return (a, _between(10, min(a, 150)));
      default:
        final a = _between(200, 800);
        return (a, _between(20, min(a, 300)));
    }
  }

  (int, int) _factors(int grade) {
    switch (grade) {
      case 1:
        return (_between(1, 5), _between(1, 5));
      case 2:
        return (_between(1, 9), _between(1, 9));
      case 3:
        if (_rand.nextBool()) {
          return (_between(2, 9), _between(2, 9));
        }
        return (_between(10, 12), _between(2, 9));
      case 4:
        return (_between(10, 25), _between(2, 9));
      case 5:
        return (_between(12, 40), _between(2, 9));
      default:
        return (_between(15, 60), _between(3, 9));
    }
  }

  Future<void> _pick(int i) async {
    if (_selected != null || _done) return;
    setState(() => _selected = i);
    final ok = _problem.options[i] == _problem.answer;
    if (ok) {
      _score++;
      _combo++;
      if (_combo > _bestCombo) _bestCombo = _combo;
    } else {
      _wrong++;
      _combo = 0;
    }
    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    setState(() {
      _selected = null;
      _problem = _nextProblem();
    });
  }

  void _finish() {
    _timer?.cancel();
    setState(() => _done = true);
    if (_score >= 10) _confetti.play();
    final total = _score + _wrong;
    LearningRecordSync.trySubmit(
      context,
      activityType: LearningActivityTypes.gameMathBlitz,
      title: '數學快閃（${widget.mode.label}／${_gradeLabel(_grade)}）',
      correctCount: _score,
      questionCount: total > 0 ? total : _score,
      durationSeconds: 60,
      meta: {
        'mode': widget.mode.name,
        'grade': _grade,
        'level': 'g$_grade',
        'best_combo': _bestCombo,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFFFA726);

    if (_done) return _resultScreen(orange);

    return Scaffold(
      appBar: AppBar(title: Text('數學快閃 · ${_gradeLabel(_grade)}')),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: _remaining / 60,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(
              _remaining <= 10 ? Colors.redAccent : orange,
            ),
            minHeight: 8,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _stat('分數', '$_score', Icons.star, orange),
                _stat('連對', '$_combo', Icons.bolt, Colors.deepOrange),
                _stat('剩餘', '$_remaining 秒', Icons.timer,
                    _remaining <= 10 ? Colors.red : Colors.black54),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFA726), Color(0xFFFFD54F)],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${_problem.expr} = ?',
                  style: const TextStyle(
                    fontSize: 44,
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
          Expanded(child: _answerBoard()),
        ],
      ),
    );
  }

  Widget _answerBoard() {
    final count = _problem.options.length;
    final rows = (count / 2).ceil();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        children: [
          for (var row = 0; row < rows; row++) ...[
            if (row > 0) const SizedBox(height: 12),
            Expanded(
              child: Row(
                children: [
                  for (var col = 0;
                      col < 2 && row * 2 + col < count;
                      col++) ...[
                    if (col > 0) const SizedBox(width: 12),
                    Expanded(child: _answerTile(row * 2 + col)),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _answerTile(int i) {
    final v = _problem.options[i];
    var bg = Colors.white;
    var border = Colors.grey.shade300;
    if (_selected == i) {
      final correct = v == _problem.answer;
      bg = correct ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE);
      border = correct ? Colors.green : Colors.red;
    }
    return InkWell(
      onTap: () => _pick(i),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border, width: 2.5),
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(8),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '$v',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }

  Widget _resultScreen(Color color) {
    String title;
    String emoji;
    if (_score >= 25) {
      title = '數學小天才！';
      emoji = '🏆';
    } else if (_score >= 15) {
      title = '很厲害！';
      emoji = '🎉';
    } else if (_score >= 8) {
      title = '不錯喔！';
      emoji = '😊';
    } else {
      title = '再挑戰一次！';
      emoji = '💪';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('挑戰結果')),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 80)),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        _row('答對題數', '$_score'),
                        const SizedBox(height: 8),
                        _row('答錯題數', '$_wrong'),
                        const SizedBox(height: 8),
                        _row('最高連對', '$_bestCombo 連'),
                        const SizedBox(height: 8),
                        _row(
                          '正確率',
                          '${_wrong + _score == 0 ? 0 : (_score * 100 / (_score + _wrong)).round()}%',
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.refresh),
                          label: const Text('再挑戰'),
                          onPressed: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => MathBlitzGame(
                                  mode: widget.mode,
                                  grade: widget.grade,
                                  includeDivision: widget.includeDivision,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          style:
                              ElevatedButton.styleFrom(backgroundColor: color),
                          icon: const Icon(Icons.home),
                          label: const Text('完成'),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String k, String v) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(k, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Text(v,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _Problem {
  final String expr;
  final int answer;
  final List<int> options;
  const _Problem({
    required this.expr,
    required this.answer,
    required this.options,
  });
}
