import 'package:flutter/material.dart';
import '../curriculum/chinese/grade1_zhuyin.dart';
import '../models/lesson.dart';
import 'vertical_zhuyin.dart';

/// 一年級國語要把國字旁注注音，方便剛學拼音的孩子讀。
bool lessonNeedsZhuyin(Lesson lesson) =>
    lesson.subjectId == 'chinese' && lesson.grade == 1;

/// 台灣課本式：國字在左，注音直排在右側，聲調在注音欄右側。
/// 連續注音（含復韻 ㄧㄡ）視為同一單元，不拆成獨立字元列。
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
          fontSize: (base.fontSize ?? 16) * 0.36,
          fontWeight: FontWeight.w700,
          height: 1,
          color: (color ?? base.color)?.withValues(alpha: 0.8) ??
              Colors.grey.shade700,
        );

    final children = <Widget>[];
    final runes = text.runes.toList();
    var i = 0;
    while (i < runes.length) {
      final ch = String.fromCharCode(runes[i]);

      // 連續注音／聲調（復韻如 ㄧㄡ）整段保留，不逐字拆欄。
      if (isZhuyinChar(ch)) {
        final start = i;
        i++;
        while (i < runes.length &&
            isZhuyinChar(String.fromCharCode(runes[i]))) {
          i++;
        }
        final cluster = String.fromCharCodes(runes.sublist(start, i));
        children.add(
          Padding(
            padding: const EdgeInsets.only(right: 2),
            child: ZhuyinSymbolLabel(cluster, style: base),
          ),
        );
        continue;
      }

      final reading = isHanChar(ch) ? grade1ZhuyinOf(ch) : null;
      if (reading == null || reading.isEmpty) {
        children.add(Text(ch, style: base));
        i++;
        continue;
      }
      children.add(
        Padding(
          padding: const EdgeInsets.only(right: 3, bottom: 1),
          child: CharWithZhuyin(
            char: ch,
            reading: reading,
            charStyle: base,
            zhuyinStyle: ruby,
          ),
        ),
      );
      i++;
    }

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
