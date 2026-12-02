import 'package:flutter/material.dart';

/// 用同樣長的色條說明分數。塗色的長度可以直接比大小。
class FractionFigure extends StatelessWidget {
  final String kind;
  final String title;
  final String caption;
  final Color accent;

  const FractionFigure({
    super.key,
    required this.kind,
    required this.title,
    required this.caption,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F3),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: accent,
            ),
          ),
          const SizedBox(height: 10),
          _scene(),
          const SizedBox(height: 10),
          Text(
            caption,
            style: const TextStyle(
              fontSize: 15,
              height: 1.45,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _scene() {
    switch (kind) {
      case 'common':
        return const Column(
          children: [
            _LabeledBar(label: '1/2', parts: 2, filled: 1),
            SizedBox(height: 8),
            _LabeledBar(label: '1/4', parts: 4, filled: 1, color: Color(0xFF42A5F5)),
            SizedBox(height: 8),
            Icon(Icons.arrow_downward_rounded, color: Color(0xFFEF6C00)),
            SizedBox(height: 4),
            _LabeledBar(label: '2/4', parts: 4, filled: 2),
            SizedBox(height: 8),
            _LabeledBar(label: '1/4', parts: 4, filled: 1, color: Color(0xFF42A5F5)),
            SizedBox(height: 8),
            _LabeledBar(label: '3/4', parts: 4, filled: 3, color: Color(0xFF66BB6A)),
          ],
        );
      case 'equal':
        return const Column(
          children: [
            _LabeledBar(label: '1/2', parts: 2, filled: 1),
            SizedBox(height: 8),
            _LabeledBar(label: '2/4', parts: 4, filled: 2),
          ],
        );
      case 'size':
        return const Column(
          children: [
            _LabeledBar(label: '1/2', parts: 2, filled: 1),
            SizedBox(height: 8),
            _LabeledBar(label: '1/4', parts: 4, filled: 1, color: Color(0xFF42A5F5)),
          ],
        );
      default:
        return const _LabeledBar(label: '1/4', parts: 4, filled: 1);
    }
  }
}

class _LabeledBar extends StatelessWidget {
  final String label;
  final int parts;
  final int filled;
  final Color color;

  const _LabeledBar({
    required this.label,
    required this.parts,
    required this.filled,
    this.color = const Color(0xFFFF8A65),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 42,
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
        ),
        Expanded(
          child: SizedBox(
            height: 36,
            child: CustomPaint(
              painter: _BarPainter(parts: parts, filled: filled, color: color),
            ),
          ),
        ),
      ],
    );
  }
}

class _BarPainter extends CustomPainter {
  final int parts;
  final int filled;
  final Color color;

  const _BarPainter({
    required this.parts,
    required this.filled,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = Radius.circular(size.height / 2);
    final rrect = RRect.fromRectAndRadius(rect, radius);
    canvas.drawRRect(
      rrect,
      Paint()..color = const Color(0xFFFFF3E0),
    );
    canvas.save();
    canvas.clipRRect(rrect);
    final slot = size.width / parts;
    final paint = Paint()..color = color;
    for (var i = 0; i < filled && i < parts; i++) {
      canvas.drawRect(Rect.fromLTWH(i * slot, 0, slot, size.height), paint);
    }
    final line = Paint()
      ..color = const Color(0xFF6D4C41)
      ..strokeWidth = 2;
    for (var i = 1; i < parts; i++) {
      final x = i * slot;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    canvas.restore();
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = const Color(0xFF6D4C41)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _BarPainter oldDelegate) {
    return oldDelegate.parts != parts ||
        oldDelegate.filled != filled ||
        oldDelegate.color != color;
  }
}
