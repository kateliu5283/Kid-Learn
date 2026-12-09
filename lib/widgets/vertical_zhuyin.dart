import 'package:flutter/material.dart';

const _toneMarks = {'ˊ', 'ˇ', 'ˋ', '˙'};

/// 是否整段都是注音符號／聲調（用來辨識例字區塊內容）。
bool looksLikeZhuyin(String text) {
  final t = text.trim();
  if (t.isEmpty) return false;
  // 注音符號 U+3105–U+3129，加上聲調；勿用易誤判的字元範圍寫法。
  return RegExp(r'^[\u3105-\u3129˙ˊˇˋ\s　]+$').hasMatch(t);
}

@visibleForTesting
class ZhuyinParts {
  final List<String> symbols;
  final String? tone;

  const ZhuyinParts(this.symbols, this.tone);
}

/// 把「ㄅㄚˋ」「˙ㄉㄜ」拆成直排符號與右側聲調。
@visibleForTesting
ZhuyinParts splitZhuyinReading(String reading) {
  String? tone;
  final symbols = <String>[];
  for (final rune in reading.runes) {
    final ch = String.fromCharCode(rune);
    if (_toneMarks.contains(ch)) {
      tone = ch;
      continue;
    }
    if (ch.trim().isEmpty) continue;
    symbols.add(ch);
  }
  return ZhuyinParts(symbols, tone);
}

/// 注音直排（聲調在右側）。
class VerticalZhuyin extends StatelessWidget {
  final String reading;
  final TextStyle? style;

  const VerticalZhuyin(
    this.reading, {
    super.key,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final base = style ??
        TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 1.05,
          color: Colors.grey.shade800,
        );
    final parts = splitZhuyinReading(reading);
    if (parts.symbols.isEmpty && parts.tone == null) {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final symbol in parts.symbols)
              Text(symbol, style: base, textAlign: TextAlign.center),
          ],
        ),
        if (parts.tone != null) ...[
          const SizedBox(width: 1),
          Text(parts.tone!, style: base),
        ],
      ],
    );
  }
}

/// 課本式：國字在左，注音直排緊貼右側。
class CharWithZhuyin extends StatelessWidget {
  final String char;
  final String reading;
  final TextStyle? charStyle;
  final TextStyle? zhuyinStyle;

  const CharWithZhuyin({
    super.key,
    required this.char,
    required this.reading,
    this.charStyle,
    this.zhuyinStyle,
  });

  @override
  Widget build(BuildContext context) {
    final base = charStyle ??
        const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          height: 1.1,
        );
    final ruby = zhuyinStyle ??
        TextStyle(
          fontSize: (base.fontSize ?? 22) * 0.42,
          fontWeight: FontWeight.w600,
          height: 1.05,
          color: Colors.grey.shade800,
        );

    return Semantics(
      label: '$char $reading',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(char, style: base, softWrap: false),
          const SizedBox(width: 2),
          VerticalZhuyin(reading, style: ruby),
        ],
      ),
    );
  }
}
