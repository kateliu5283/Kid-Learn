import 'package:flutter/material.dart';
import '../curriculum/chinese/grade1_zhuyin.dart';
import '../models/lesson.dart';
import 'vertical_zhuyin.dart';

/// 一年級國語要把國字旁注注音，方便剛學拼音的孩子讀。
bool lessonNeedsZhuyin(Lesson lesson) =>
    lesson.subjectId == 'chinese' && lesson.grade == 1;

/// 台灣課本式：國字在左，注音直排在右側，聲調在注音欄右側。
/// 國字與注音同一列，不上下分行；連續注音符合成一段（復韻不拆開換行）。
class ZhuyinText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextStyle? zhuyinStyle;
  final TextAlign? textAlign;
  final Color? color;

  const ZhuyinText(
    this.text, {
    super.key,
    this.style,
    this.zhuyinStyle,
    this.textAlign,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final base = (style ?? DefaultTextStyle.of(context).style).copyWith(
      color: color ?? style?.color,
      height: 1.15,
    );
    final ruby = zhuyinStyle ??
        TextStyle(
          fontSize: (base.fontSize ?? 16) * 0.38,
          fontWeight: FontWeight.w600,
          height: 1.05,
          color: (color ?? base.color)?.withValues(alpha: 0.8) ??
              Colors.grey.shade700,
        );

    final children = <Widget>[];
    final buffer = StringBuffer();

    void flushPlain() {
      if (buffer.isEmpty) return;
      children.add(Text(buffer.toString(), style: base, softWrap: false));
      buffer.clear();
    }

    for (final rune in text.runes) {
      final ch = String.fromCharCode(rune);
      final reading = isHanChar(ch) ? grade1ZhuyinOf(ch) : null;
      if (reading == null || reading.isEmpty) {
        buffer.write(ch);
        continue;
      }
      flushPlain();
      children.add(
        Padding(
          padding: const EdgeInsets.only(right: 4),
          child: CharWithZhuyin(
            char: ch,
            reading: reading,
            charStyle: base,
            zhuyinStyle: ruby,
          ),
        ),
      );
    }
    flushPlain();

    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Wrap(
        alignment: _wrapAlign(textAlign),
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 0,
        runSpacing: 4,
        children: children,
      ),
    );
  }

  WrapAlignment _wrapAlign(TextAlign? align) {
    switch (align) {
      case TextAlign.center:
        return WrapAlignment.center;
      case TextAlign.right:
      case TextAlign.end:
        return WrapAlignment.end;
      default:
        return WrapAlignment.start;
    }
  }
}
