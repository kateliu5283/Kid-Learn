import 'package:flutter/material.dart';
import '../curriculum/chinese/grade1_zhuyin.dart';
import '../models/lesson.dart';

/// 一年級國語要把國字旁注注音，方便剛學拼音的孩子讀。
bool lessonNeedsZhuyin(Lesson lesson) =>
    lesson.subjectId == 'chinese' && lesson.grade == 1;

/// 把國字排成「上注音、下國字」；非國字（注音符號、標點）原樣排列。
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
      height: 1.05,
    );
    final ruby = (zhuyinStyle ??
            TextStyle(
              fontSize: (base.fontSize ?? 16) * 0.42,
              fontWeight: FontWeight.w600,
              height: 1,
              color: (color ?? base.color)?.withValues(alpha: 0.75) ??
                  Colors.grey.shade700,
            ));

    final children = <Widget>[];
    for (final rune in text.runes) {
      final ch = String.fromCharCode(rune);
      final reading = isHanChar(ch) ? grade1ZhuyinOf(ch) : null;
      if (reading == null || reading.isEmpty) {
        children.add(
          Text(ch, style: base),
        );
        continue;
      }
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1.5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(reading, style: ruby, textAlign: TextAlign.center),
              const SizedBox(height: 1),
              Text(ch, style: base),
            ],
          ),
        ),
      );
    }

    return Stack(
      alignment: Alignment.centerLeft,
      children: [
        // 保留完整字串，方便測試 find.text／讀屏語意。
        IgnorePointer(
          child: Opacity(
            opacity: 0,
            child: Text(text, style: base.copyWith(fontSize: 1, height: 1)),
          ),
        ),
        Semantics(
          label: text,
          excludeSemantics: true,
          child: Wrap(
            alignment: _wrapAlign(textAlign),
            crossAxisAlignment: WrapCrossAlignment.end,
            children: children,
          ),
        ),
      ],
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
