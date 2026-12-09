import 'package:flutter/material.dart';

import '../curriculum/chinese/primer/zhuyin_key_visuals.dart';

/// 首冊預習「重點」：聲母／韻母用符號卡＋短說明，拼合用算式圖，不只文字條。
class ZhuyinKeyPointsView extends StatelessWidget {
  final Color accent;
  final ZhuyinKeyVisual visual;

  const ZhuyinKeyPointsView({
    super.key,
    required this.accent,
    required this.visual,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (visual.initials.isNotEmpty) ...[
          _SymbolGroupCard(
            accent: accent,
            title: '聲母',
            subtitle: '字音最前面的音',
            symbols: visual.initials,
            tone: const Color(0xFFE57373),
            icon: Icons.record_voice_over_rounded,
          ),
          const SizedBox(height: 12),
        ],
        if (visual.finals.isNotEmpty) ...[
          _SymbolGroupCard(
            accent: accent,
            title: '韻母',
            subtitle: '接在聲母後面的音',
            symbols: visual.finals,
            tone: const Color(0xFF64B5F6),
            icon: Icons.music_note_rounded,
          ),
          const SizedBox(height: 12),
        ],
        if (visual.blend != null) ...[
          _BlendCard(accent: accent, blend: visual.blend!),
          const SizedBox(height: 12),
        ],
        if (visual.initials.isNotEmpty && visual.finals.isNotEmpty) ...[
          _OrderCard(accent: accent),
          const SizedBox(height: 12),
        ],
        for (final point in visual.extraPoints) ...[
          _ExtraPointCard(text: point, accent: accent),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _SymbolGroupCard extends StatelessWidget {
  final Color accent;
  final String title;
  final String subtitle;
  final List<String> symbols;
  final Color tone;
  final IconData icon;

  const _SymbolGroupCard({
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.symbols,
    required this.tone,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: tone.withValues(alpha: 0.95), size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: accent,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final symbol in symbols)
                _SymbolChip(symbol: symbol, tone: tone),
            ],
          ),
        ],
      ),
    );
  }
}

class _SymbolChip extends StatelessWidget {
  final String symbol;
  final Color tone;

  const _SymbolChip({required this.symbol, required this.tone});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tone.withValues(alpha: 0.35)),
      ),
      alignment: Alignment.center,
      child: Text(
        symbol,
        softWrap: false,
        style: TextStyle(
          fontSize: symbol.length > 1 ? 22 : 26,
          fontWeight: FontWeight.w900,
          color: tone.withValues(alpha: 0.95),
          height: 1.05,
        ),
      ),
    );
  }
}

class _BlendCard extends StatelessWidget {
  final Color accent;
  final ZhuyinBlendExample blend;

  const _BlendCard({required this.accent, required this.blend});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFFE082)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.extension_rounded, color: accent, size: 22),
              const SizedBox(width: 8),
              Text(
                '拼一拼',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '先找聲母，再接韻母',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _BlendPiece(
                  label: '聲母',
                  value: blend.initial,
                  color: const Color(0xFFE57373),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  '＋',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                ),
              ),
              Expanded(
                child: _BlendPiece(
                  label: '韻母',
                  value: blend.finalSound,
                  color: const Color(0xFF64B5F6),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  '＝',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                ),
              ),
              Expanded(
                child: _BlendPiece(
                  label: '例字',
                  value: blend.word,
                  color: accent,
                  large: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BlendPiece extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool large;

  const _BlendPiece({
    required this.label,
    required this.value,
    required this.color,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            softWrap: false,
            style: TextStyle(
              fontSize: large ? 28 : (value.length > 1 ? 22 : 26),
              fontWeight: FontWeight.w900,
              color: color,
              height: 1.05,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Color accent;

  const _OrderCard({required this.accent});

  @override
  Widget build(BuildContext context) {
    Widget step(String text, Color color) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: color.withValues(alpha: 0.95),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.route_rounded, color: accent, size: 22),
              const SizedBox(width: 8),
              Text(
                '拼讀順序',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              step('聲母', const Color(0xFFE57373)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(Icons.arrow_forward_rounded, size: 20),
              ),
              step('韻母', const Color(0xFF64B5F6)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(Icons.arrow_forward_rounded, size: 20),
              ),
              step('聲調', accent),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExtraPointCard extends StatelessWidget {
  final String text;
  final Color accent;

  const _ExtraPointCard({required this.text, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.star_rounded, color: accent, size: 22),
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
