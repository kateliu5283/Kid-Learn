import 'package:flutter/material.dart';
import '../models/lesson_block.dart';
import '../services/lesson_content_parser.dart';
import '../models/lesson.dart';
import 'lesson_figure.dart';
import '../curriculum/pictures/lesson_pictures.dart';
import 'zhuyin_text.dart';
import 'vertical_zhuyin.dart';

Widget _lessonBodyText(
  String text, {
  required bool withZhuyin,
  TextStyle? style,
  Color? color,
  TextAlign? textAlign,
}) {
  if (withZhuyin) {
    return ZhuyinText(text, style: style, color: color, textAlign: textAlign);
  }
  return Text(
    text,
    style: style?.copyWith(color: color) ?? (color == null ? null : TextStyle(color: color)),
    textAlign: textAlign,
  );
}

/// 以圖文卡片呈現單元教學內容（課文、範例、步驟、注音等）。
class LessonTeachingView extends StatelessWidget {
  final Lesson lesson;
  final Color accent;
  final bool compact;
  /// 僅顯示前 N 個區塊（首頁預覽用）；null 表示全部。
  final int? maxBlocks;
  final bool showSectionLabels;
  /// 已切好的這一頁區塊。有值時不再自行解析整課。
  final List<LessonBlock>? blocks;

  const LessonTeachingView({
    super.key,
    required this.lesson,
    required this.accent,
    this.compact = false,
    this.maxBlocks,
    this.showSectionLabels = true,
    this.blocks,
  });

  static const _sectionIntro = {
    LessonBlockKind.intro,
    LessonBlockKind.heading,
    LessonBlockKind.paragraph,
  };
  static const _sectionFocus = {
    LessonBlockKind.bullet,
    LessonBlockKind.phonics,
    LessonBlockKind.example,
    LessonBlockKind.compare,
  };
  static const _sectionDo = {LessonBlockKind.step};
  static const _sectionThink = {LessonBlockKind.tip};

  @override
  Widget build(BuildContext context) {
    final parsed = this.blocks ??
        withLessonPictures(lesson, LessonContentParser.blocksFor(lesson));
    final allBlocks = parsed;
    final withZhuyin = lessonNeedsZhuyin(lesson);
    if (allBlocks.isEmpty) {
      return _ParagraphCard(
        text: lesson.summary.isNotEmpty ? lesson.summary : lesson.content,
        accent: accent,
        withZhuyin: withZhuyin,
      );
    }

    final blocks = maxBlocks != null && maxBlocks! < allBlocks.length
        ? allBlocks.sublist(0, maxBlocks!)
        : allBlocks;

    if (!showSectionLabels) {
      return _buildFlat(blocks, withZhuyin: withZhuyin);
    }

    final sections = _groupSections(blocks);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final section in sections) ...[
          _SectionHeader(label: section.label, icon: section.icon, color: accent),
          SizedBox(height: compact ? 8 : 10),
          _buildFlat(section.blocks, withZhuyin: withZhuyin),
          SizedBox(height: compact ? 14 : 18),
        ],
        if (maxBlocks != null && allBlocks.length > maxBlocks!)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '還有 ${allBlocks.length - maxBlocks!} 段內容，點「開始學習」看完整課文',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ),
      ],
    );
  }

  Widget _buildFlat(List<LessonBlock> blocks, {required bool withZhuyin}) {
    final widgets = <Widget>[];
    var i = 0;
    while (i < blocks.length) {
      if (blocks[i].kind == LessonBlockKind.phonics) {
        final group = <LessonBlock>[];
        while (i < blocks.length && blocks[i].kind == LessonBlockKind.phonics) {
          group.add(blocks[i]);
          i++;
        }
        widgets.add(_PhonicsGridCard(blocks: group, accent: accent, compact: compact));
        continue;
      }
      widgets.add(
        _BlockCard(
          block: blocks[i],
          accent: accent,
          compact: compact,
          withZhuyin: withZhuyin,
        ),
      );
      if (i < blocks.length - 1) {
        widgets.add(SizedBox(height: compact ? 8 : 12));
      }
      i++;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: widgets,
    );
  }

  List<_TeachingSection> _groupSections(List<LessonBlock> blocks) {
    final pictures = <LessonBlock>[];
    final intro = <LessonBlock>[];
    final focus = <LessonBlock>[];
    final doing = <LessonBlock>[];
    final think = <LessonBlock>[];

    for (final b in blocks) {
      if (b.kind == LessonBlockKind.figure) {
        pictures.add(b);
      } else if (_sectionIntro.contains(b.kind)) {
        intro.add(b);
      } else if (_sectionFocus.contains(b.kind)) {
        focus.add(b);
      } else if (_sectionDo.contains(b.kind)) {
        doing.add(b);
      } else if (_sectionThink.contains(b.kind)) {
        think.add(b);
      } else {
        focus.add(b);
      }
    }

    final out = <_TeachingSection>[];
    if (pictures.isNotEmpty) {
      out.add(_TeachingSection('看圖學', Icons.image_rounded, pictures));
    }
    if (intro.isNotEmpty) {
      out.add(_TeachingSection('認識這一課', Icons.auto_stories_rounded, intro));
    }
    if (focus.isNotEmpty) {
      out.add(_TeachingSection('重點整理', Icons.star_rounded, focus));
    }
    if (doing.isNotEmpty) {
      out.add(_TeachingSection('跟著做', Icons.pan_tool_alt_rounded, doing));
    }
    if (think.isNotEmpty) {
      out.add(_TeachingSection('想一想', Icons.lightbulb_rounded, think));
    }
    if (out.isEmpty) {
      out.add(_TeachingSection('課文內容', Icons.menu_book_rounded, blocks));
    }
    return out;
  }
}

class _TeachingSection {
  final String label;
  final IconData icon;
  final List<LessonBlock> blocks;
  const _TeachingSection(this.label, this.icon, this.blocks);
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _SectionHeader({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: compactIconSize(context)),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ],
    );
  }

  double compactIconSize(BuildContext context) => 20;
}

class _BlockCard extends StatelessWidget {
  final LessonBlock block;
  final Color accent;
  final bool compact;
  final bool withZhuyin;

  const _BlockCard({
    required this.block,
    required this.accent,
    required this.compact,
    required this.withZhuyin,
  });

  @override
  Widget build(BuildContext context) {
    switch (block.kind) {
      case LessonBlockKind.intro:
        return _IntroCard(text: block.text, accent: accent, compact: compact, withZhuyin: withZhuyin);
      case LessonBlockKind.heading:
        return _HeadingLabel(text: block.text, accent: accent, withZhuyin: withZhuyin);
      case LessonBlockKind.paragraph:
        return _ParagraphCard(text: block.text, accent: accent, compact: compact, withZhuyin: withZhuyin);
      case LessonBlockKind.bullet:
        return _BulletCard(block: block, accent: accent, compact: compact, withZhuyin: withZhuyin);
      case LessonBlockKind.example:
        return _ExampleCard(block: block, accent: accent, compact: compact, withZhuyin: withZhuyin);
      case LessonBlockKind.step:
        return _StepCard(block: block, accent: accent, compact: compact, withZhuyin: withZhuyin);
      case LessonBlockKind.tip:
        return _TipCard(text: block.text, accent: accent, compact: compact, withZhuyin: withZhuyin);
      case LessonBlockKind.compare:
        return _CompareCard(text: block.text, accent: accent, compact: compact, withZhuyin: withZhuyin);
      case LessonBlockKind.phonics:
        return _PhonicsGridCard(blocks: [block], accent: accent, compact: compact);
      case LessonBlockKind.figure:
        return LessonFigure(
          kind: block.leading ?? 'parts',
          title: block.title ?? '看圖',
          caption: block.text,
          detail: block.trailing,
          accent: accent,
        );
    }
  }
}

class _IntroCard extends StatelessWidget {
  final String text;
  final Color accent;
  final bool compact;
  final bool withZhuyin;

  const _IntroCard({
    required this.text,
    required this.accent,
    required this.compact,
    this.withZhuyin = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 14 : 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [accent.withValues(alpha: 0.15), accent.withValues(alpha: 0.05)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.auto_stories_rounded, color: accent, size: compact ? 24 : 28),
          const SizedBox(width: 12),
          Expanded(
            child: _lessonBodyText(
              text,
              withZhuyin: withZhuyin,
              style: TextStyle(
                fontSize: compact ? 15 : 17,
                height: 1.55,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeadingLabel extends StatelessWidget {
  final String text;
  final Color accent;
  final bool withZhuyin;

  const _HeadingLabel({
    required this.text,
    required this.accent,
    this.withZhuyin = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 2),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: _lessonBodyText(
              text,
              withZhuyin: withZhuyin,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ParagraphCard extends StatelessWidget {
  final String text;
  final Color accent;
  final bool compact;
  final bool withZhuyin;

  const _ParagraphCard({
    required this.text,
    required this.accent,
    this.compact = false,
    this.withZhuyin = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: _lessonBodyText(
        text,
        withZhuyin: withZhuyin,
        style: TextStyle(fontSize: compact ? 14 : 16, height: 1.75),
      ),
    );
  }
}

class _BulletCard extends StatelessWidget {
  final LessonBlock block;
  final Color accent;
  final bool compact;
  final bool withZhuyin;

  const _BulletCard({
    required this.block,
    required this.accent,
    required this.compact,
    this.withZhuyin = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasLeading = block.leading != null && block.leading!.isNotEmpty;
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasLeading)
            Container(
              width: compact ? 40 : 48,
              height: compact ? 40 : 48,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                block.leading!,
                style: TextStyle(fontSize: compact ? 20 : 24),
              ),
            )
          else
            Icon(Icons.check_circle_rounded, color: accent, size: 22),
          SizedBox(width: hasLeading ? 12 : 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (block.title != null)
                  Text(
                    block.title!,
                    style: TextStyle(
                      fontSize: compact ? 15 : 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                _lessonBodyText(
                  block.text,
                  withZhuyin: withZhuyin,
                  style: TextStyle(
                    fontSize: compact ? 13 : 14,
                    height: 1.5,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExampleCard extends StatelessWidget {
  final LessonBlock block;
  final Color accent;
  final bool compact;
  final bool withZhuyin;

  const _ExampleCard({
    required this.block,
    required this.accent,
    required this.compact,
    this.withZhuyin = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFE082)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                block.leading ?? '',
                style: TextStyle(fontSize: compact ? 18 : 22, height: 1.3),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Icon(Icons.arrow_forward_rounded, color: accent, size: 28),
          ),
          Expanded(
            flex: 3,
            child: _lessonBodyText(
              block.text,
              withZhuyin: withZhuyin,
              style: TextStyle(
                fontSize: compact ? 14 : 15,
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

class _StepCard extends StatelessWidget {
  final LessonBlock block;
  final Color accent;
  final bool compact;
  final bool withZhuyin;

  const _StepCard({
    required this.block,
    required this.accent,
    required this.compact,
    this.withZhuyin = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Text(
              block.leading ?? '•',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _lessonBodyText(
              block.text,
              withZhuyin: withZhuyin,
              style: TextStyle(
                fontSize: compact ? 14 : 15,
                height: 1.55,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final String text;
  final Color accent;
  final bool compact;
  final bool withZhuyin;

  const _TipCard({
    required this.text,
    required this.accent,
    required this.compact,
    this.withZhuyin = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFA5D6A7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_rounded, color: Color(0xFF43A047), size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: _lessonBodyText(
              text,
              withZhuyin: withZhuyin,
              style: TextStyle(
                fontSize: compact ? 13 : 14,
                height: 1.5,
                color: const Color(0xFF2E7D32),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompareCard extends StatelessWidget {
  final String text;
  final Color accent;
  final bool compact;
  final bool withZhuyin;

  const _CompareCard({
    required this.text,
    required this.accent,
    required this.compact,
    this.withZhuyin = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: 0.12),
            accent.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.compare_arrows_rounded, color: accent, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: _lessonBodyText(
              text,
              withZhuyin: withZhuyin,
              style: TextStyle(
                fontSize: compact ? 14 : 15,
                fontWeight: FontWeight.w700,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhonicsGridCard extends StatelessWidget {
  final List<LessonBlock> blocks;
  final Color accent;
  final bool compact;

  const _PhonicsGridCard({
    required this.blocks,
    required this.accent,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.spellcheck_rounded, color: accent, size: 20),
              const SizedBox(width: 6),
              Text(
                '注音與例字',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 每列一個字／符號，全寬橫向閱讀，避免窄卡把說明直向硬切。
          Column(
            children: [
              for (var i = 0; i < blocks.length; i++) ...[
                if (i > 0) SizedBox(height: compact ? 8 : 10),
                _PhonicsRow(
                  block: blocks[i],
                  accent: accent,
                  compact: compact,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _PhonicsRow extends StatelessWidget {
  final LessonBlock block;
  final Color accent;
  final bool compact;

  const _PhonicsRow({
    required this.block,
    required this.accent,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final parts = _PhonicsParts.parse(block);
    final charStyle = TextStyle(
      fontSize: compact ? 22 : 26,
      fontWeight: FontWeight.w900,
      height: 1.1,
    );
    final zhuyinStyle = TextStyle(
      fontSize: compact ? 12 : 13,
      fontWeight: FontWeight.w700,
      height: 1.05,
      color: Colors.grey.shade800,
    );
    final meaningStyle = TextStyle(
      fontSize: compact ? 14 : 15,
      fontWeight: FontWeight.w600,
      height: 1.45,
      color: Colors.grey.shade800,
    );

    // 一律橫向一列：符號／例字在左，注音直排在國字右側；禁止國字與注音上下分行。
    final children = <Widget>[];

    if (parts.symbol != null) {
      children.add(
        SizedBox(
          width: compact ? 36 : 44,
          child: Text(
            parts.symbol!,
            textAlign: TextAlign.center,
            softWrap: false,
            style: TextStyle(
              fontSize: compact ? 24 : 28,
              fontWeight: FontWeight.w900,
              color: accent,
              height: 1.1,
            ),
          ),
        ),
      );
      children.add(SizedBox(width: compact ? 10 : 12));
    }

    if (parts.example != null && parts.reading != null) {
      children.add(
        CharWithZhuyin(
          char: parts.example!,
          reading: parts.reading!,
          charStyle: parts.symbol == null
              ? TextStyle(
                  fontSize: compact ? 24 : 28,
                  fontWeight: FontWeight.w900,
                  color: accent,
                  height: 1.1,
                )
              : charStyle,
          zhuyinStyle: zhuyinStyle,
        ),
      );
    } else if (parts.example != null) {
      children.add(Text(parts.example!, softWrap: false, style: charStyle));
    } else if (parts.reading != null) {
      children.add(VerticalZhuyin(parts.reading!, style: zhuyinStyle));
    }

    if (parts.meaning != null) {
      children.add(SizedBox(width: compact ? 10 : 12));
      children.add(
        Expanded(
          child: Text(
            parts.meaning!,
            softWrap: true,
            style: meaningStyle,
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: compact ? 10 : 12,
        horizontal: compact ? 10 : 14,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: children,
      ),
    );
  }
}

/// 解析注音列：支援「ㄅ + 爸\\nㄅㄚˋ」、生字「這 + ㄓㄜˋ\\n說明」、單行「爸 ㄅㄚˋ」。
class _PhonicsParts {
  final String? symbol;
  final String? example;
  final String? reading;
  final String? meaning;

  const _PhonicsParts({
    this.symbol,
    this.example,
    this.reading,
    this.meaning,
  });

  static _PhonicsParts parse(LessonBlock block) {
    final leading = (block.leading ?? '').trim();
    final rawLines = block.text
        .split(RegExp(r'[\r\n]+'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    // 單行「爸 ㄅㄚˋ」或「爸　ㄅㄚˋ」→ 拆成例字＋注音
    var lines = rawLines;
    if (lines.length == 1) {
      final m = RegExp(
        r'^(\S+)\s+([ㄅ-ㄩ˙ˊˇˋ]+)$',
      ).firstMatch(lines.first);
      if (m != null) {
        lines = [m.group(1)!, m.group(2)!];
      }
    }

    if (looksLikeZhuyin(leading) && lines.isNotEmpty) {
      // 首冊：leading=注音符號，text=例字 + 注音 + 可選說明
      final example = lines.first;
      String? reading;
      String? meaning;
      if (lines.length > 1 && looksLikeZhuyin(lines[1])) {
        reading = lines[1];
        if (lines.length > 2) meaning = lines.sublist(2).join(' ');
      } else if (lines.length > 1) {
        meaning = lines.sublist(1).join(' ');
      }
      return _PhonicsParts(
        symbol: leading,
        example: example,
        reading: reading,
        meaning: meaning,
      );
    }

    if (leading.isNotEmpty && lines.isNotEmpty && looksLikeZhuyin(lines.first)) {
      // 生字課：leading=國字，text=注音 + 說明
      return _PhonicsParts(
        example: leading,
        reading: lines.first,
        meaning: lines.length > 1 ? lines.sublist(1).join(' ') : null,
      );
    }

    if (leading.isNotEmpty) {
      return _PhonicsParts(
        symbol: looksLikeZhuyin(leading) ? leading : null,
        example: looksLikeZhuyin(leading) ? null : leading,
        meaning: lines.isNotEmpty ? lines.join(' ') : block.text,
      );
    }

    return _PhonicsParts(meaning: block.text);
  }
}
