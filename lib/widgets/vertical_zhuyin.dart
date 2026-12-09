import 'package:flutter/material.dart';

const _toneMarks = {'ˊ', 'ˇ', 'ˋ', '˙'};

/// 是否整段都是注音符號／聲調（用來辨識例字區塊內容）。
bool looksLikeZhuyin(String text) {
  final t = text.trim();
  if (t.isEmpty) return false;
  // 注音符號 U+3105–U+3129，加上聲調；勿用易誤判的字元範圍寫法。
  return RegExp(r'^[\u3105-\u3129˙ˊˇˋ\s　]+$').hasMatch(t);
}

bool isZhuyinChar(String ch) =>
    ch.isNotEmpty && RegExp(r'^[\u3105-\u3129˙ˊˇˋ]$').hasMatch(ch);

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

/// 注音直排（聲調在右側）。緊湊一欄，不把復韻拆成鬆散多列。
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
    final fontSize = style?.fontSize ?? 12;
    final base = (style ??
            TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade800,
            ))
        .copyWith(
      height: 1,
      fontSize: fontSize,
      letterSpacing: 0,
    );
    final parts = splitZhuyinReading(reading);
    if (parts.symbols.isEmpty && parts.tone == null) {
      return const SizedBox.shrink();
    }

    // 單一 Text 直排（以換行連接），避免多個 Text 造成鬆散「獨立字元列」。
    final stacked = parts.symbols.join('\n');
    final columnWidth = fontSize * 1.05;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: columnWidth,
          child: Text(
            stacked,
            textAlign: TextAlign.center,
            softWrap: false,
            style: base,
          ),
        ),
        if (parts.tone != null) ...[
          SizedBox(width: fontSize * 0.05),
          Text(parts.tone!, style: base, softWrap: false),
        ],
      ],
    );
  }
}

/// 課本式：國字在左，注音直排緊貼右側，同一視覺單元。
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
    final base = (charStyle ??
            const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ))
        .copyWith(height: 1.05);
    final rubySize = (base.fontSize ?? 22) * 0.36;
    final ruby = (zhuyinStyle ??
            TextStyle(
              fontSize: rubySize,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade800,
            ))
        .copyWith(
      fontSize: zhuyinStyle?.fontSize ?? rubySize,
      height: 1,
      letterSpacing: 0,
    );

    return Semantics(
      label: '$char $reading',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(char, style: base, softWrap: false),
          const SizedBox(width: 1),
          VerticalZhuyin(reading, style: ruby),
        ],
      ),
    );
  }
}

/// 大注音符號（可含復韻如 ㄧㄡ、ㄨㄛ）：禁止窄寬換行拆成兩列。
class ZhuyinSymbolLabel extends StatelessWidget {
  final String symbol;
  final TextStyle? style;
  final double? maxWidth;

  const ZhuyinSymbolLabel(
    this.symbol, {
    super.key,
    this.style,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final child = Text(
      symbol,
      softWrap: false,
      maxLines: 1,
      overflow: TextOverflow.visible,
      textAlign: TextAlign.center,
      style: style,
    );
    if (maxWidth == null) return child;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth!),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: child,
      ),
    );
  }
}
