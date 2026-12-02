import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../curriculum/catalog.dart';
import '../../curriculum/handwriting/character_sets.dart';
import '../../curriculum/handwriting/lesson_writing.dart';
import '../../curriculum/handwriting/stroke_templates.dart';
import '../../models/lesson.dart';
import '../../providers/progress_provider.dart';
import 'handwriting_practice_screen.dart';
import 'stroke_order_challenge_screen.dart';

class HandwritingHubScreen extends StatefulWidget {
  const HandwritingHubScreen({super.key});

  @override
  State<HandwritingHubScreen> createState() => _HandwritingHubScreenState();
}

class _HandwritingHubScreenState extends State<HandwritingHubScreen> {
  TextbookPublisher? _publisher = TextbookPublisher.kangxuan;
  Semester? _semester;

  @override
  Widget build(BuildContext context) {
    final grade = context.watch<ProgressProvider>().profile.grade;
    final gradeLessons = kLessons
        .where((lesson) =>
            lesson.grade == grade &&
            lesson.subjectId == 'chinese' &&
            lesson.writingPractice.isNotEmpty)
        .toList();
    final hasPublisher = gradeLessons.any((lesson) => lesson.publisher != null);
    final inSemester = gradeLessons.where((lesson) {
      if (_semester != null && lesson.semester != _semester) return false;
      return true;
    }).toList();
    final filtered = lessonsForPublisherView(
      inSemester,
      hasPublisher ? _publisher : null,
    )..sort((a, b) {
        final semCmp =
            (a.semester?.index ?? 99).compareTo(b.semester?.index ?? 99);
        if (semCmp != 0) return semCmp;
        final partCmp = (a.part?.order ?? 99).compareTo(b.part?.order ?? 99);
        if (partCmp != 0) return partCmp;
        return (a.unit ?? 99).compareTo(b.unit ?? 99);
      });
    final lessonSets = writingSetsFor(filtered);
    final sorted = [
      for (final set in kCharacterSets)
        if (set.grade == grade) set,
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('國字手寫練習')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEF5350), Color(0xFFFF8A65)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.brush, color: Colors.white, size: 40),
                SizedBox(width: 14),
                Expanded(
                  child: Text(
                    '用手指在畫布上寫國字；點選 ✨ 挑戰模式，\n系統會依「筆順、起筆、方向、形狀」打分數！',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (hasPublisher) ...[
            const Text(
              '課本生字',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            _filterRow(
              label: '課本',
              children: [
                _chip('全部', _publisher == null, () {
                  setState(() => _publisher = null);
                }),
                for (final publisher in TextbookPublisher.values)
                  _chip(publisher.label, _publisher == publisher, () {
                    setState(() => _publisher = publisher);
                  }),
              ],
            ),
            const SizedBox(height: 6),
            _filterRow(
              label: '學期',
              children: [
                _chip('全部', _semester == null, () {
                  setState(() => _semester = null);
                }),
                _chip('上學期', _semester == Semester.first, () {
                  setState(() => _semester = Semester.first);
                }),
                _chip('下學期', _semester == Semester.second, () {
                  setState(() => _semester = Semester.second);
                }),
              ],
            ),
            const SizedBox(height: 10),
            if (lessonSets.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  '這個課本和學期還沒有生字練習',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              )
            else
              ...lessonSets.map((s) => _buildSetCard(context, s)),
            const SizedBox(height: 8),
          ],
          const Text(
            '通用字',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          ...sorted.map((s) => _buildSetCard(context, s)),
        ],
      ),
    );
  }

  Widget _filterRow({required String label, required List<Widget> children}) {
    return Row(
      children: [
        SizedBox(
          width: 44,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final child in children) ...[
                  child,
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _chip(String text, bool selected, VoidCallback onTap) {
    const color = Color(0xFFEF5350);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? color : Colors.grey.shade300),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13,
            color: selected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildSetCard(BuildContext context, CharacterSet set) {
    final challengeCount =
        set.characters.where((c) => hasTemplate(c.char)).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => HandwritingPracticeScreen(set: set),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF5350).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        set.characters.first.char,
                        style: const TextStyle(
                          fontSize: 32,
                          color: Color(0xFFEF5350),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  set.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${set.grade} 年級',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${set.description}　共 ${set.characters.length} 字',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 4,
                            children: set.characters
                                .map((c) => Text(
                                      c.char,
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Colors.grey.shade700,
                                      ),
                                    ))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right,
                        color: Colors.grey, size: 28),
                  ],
                ),
                if (challengeCount > 0) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.brush, size: 16),
                          label: const Text('一般練習',
                              style: TextStyle(fontSize: 13)),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    HandwritingPracticeScreen(set: set),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton.icon(
                          icon: const Icon(Icons.auto_awesome, size: 16),
                          label: Text(
                            '筆順挑戰 ($challengeCount)',
                            style: const TextStyle(fontSize: 13),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF5E35B1),
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    StrokeOrderChallengeScreen(set: set),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
