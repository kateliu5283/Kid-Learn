import 'package:flutter/material.dart';

import 'fraction_figure.dart';

/// 單元圖解。分數沿用色條，其他主題用對應的圖。
class LessonFigure extends StatelessWidget {
  final String kind;
  final String title;
  final String caption;
  final String? detail;
  final Color accent;

  const LessonFigure({
    super.key,
    required this.kind,
    required this.title,
    required this.caption,
    required this.accent,
    this.detail,
  });

  static const _fractionKinds = {'common', 'equal', 'size', 'parts'};

  @override
  Widget build(BuildContext context) {
    if (_fractionKinds.contains(kind)) {
      return FractionFigure(
        kind: kind,
        title: title,
        caption: caption,
        accent: accent,
      );
    }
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
          _scene(kind, detail),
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
}

Widget _scene(String kind, String? detail) {
  switch (kind) {
    case 'add':
      return const _AddSub(showSub: false);
    case 'sub':
      return const _AddSub(showAdd: false);
    case 'addsub':
      return const _AddSub();
    case 'mul':
      return const _MulGrid();
    case 'div':
      return const _Share();
    case 'count':
      return const _Dots(count: 8, color: Color(0xFFFF8A65));
    case 'countTen':
      return const _CountTen();
    case 'place':
      return const _Place();
    case 'decimal':
      return const _DecimalPlaces();
    case 'decimalColumn':
      return const _VerticalSum(
        lines: ['  1.20', '+ 0.35', '  1.55'],
      );
    case 'column':
      return const _VerticalSum(lines: ['  18', '+ 25', '  43']);
    case 'line':
      return const _NumberLine(marks: ['0', '0.5', '1'], highlight: 1);
    case 'round':
      return const _NumberLine(marks: ['10', '17', '20'], highlight: 2);
    case 'clock':
      return const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _Clock(hour: 3, minute: 0, label: '3:00'),
          _Clock(hour: 4, minute: 30, label: '4:30'),
        ],
      );
    case 'clockHour':
      return const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _Clock(hour: 3, minute: 0, label: '3 點'),
          _Clock(hour: 8, minute: 0, label: '8 點'),
        ],
      );
    case 'calendar':
      return const _Calendar();
    case 'coins':
      return const _Coins();
    case 'ruler':
      return const _Ruler();
    case 'compareLength':
      return const _CompareLength();
    case 'informalLength':
      return const _InformalLength();
    case 'balance':
      return const _Balance();
    case 'cups':
      return const _Cups();
    case 'grid':
      return const _AreaGrid();
    case 'angle':
      return const _Angles();
    case 'circle':
      return const _Pie();
    case 'shapes':
      return const _Shapes();
    case 'solids':
      return const _Solids();
    case 'chart':
      return const _Bars();
    case 'pattern':
      return const _Pattern();
    case 'factors':
      return const _MulGrid(label: '3 × 4 = 12');
    case 'percent':
      return const _Percent();
    case 'ratio':
      return const _TwoBars();
    case 'speed':
      return const _Speed();
    case 'steps':
      return const _Steps();
    case 'units':
      return const _Units();
    case 'order':
      return const _Order();
    case 'lines':
      return const _Lines();
    case 'road':
      return const _Road();
    case 'states':
      return const _States();
    case 'plant':
      return const _Plant();
    case 'chain':
      return const _Chain();
    case 'weather':
      return const _Weather();
    case 'daynight':
      return const _DayNight();
    case 'magnet':
      return const _Magnet();
    case 'circuit':
      return const _Circuit();
    case 'sound':
      return const _Sound();
    case 'light':
      return const _Light();
    case 'layers':
      return const _Layers();
    case 'lever':
      return const _Lever();
    case 'thermo':
      return const _Thermo();
    case 'ph':
      return const _Ph();
    case 'earth':
      return const _Earth();
    case 'senses':
      return const _Senses();
    case 'homes':
      return const _Homes();
    case 'family':
      return const _People(count: 3, label: '家人');
    case 'compass':
      return const _Compass();
    case 'timeline':
      return const _Timeline();
    case 'market':
      return const _Market();
    case 'vote':
      return const _Vote();
    case 'festival':
      return const _Festival();
    case 'people':
      return const _People(count: 5, label: '人變多');
    case 'island':
      return const _Island();
    case 'colors':
      return const _Colors();
    case 'food':
      return const _Food();
    case 'animal':
      return const _Animal();
    case 'school':
      return const _School();
    case 'talk':
      return _Talk(sentence: detail ?? 'Hello');
    case 'action':
      return const _Action();
    case 'moon':
      return const _Moon();
    case 'book':
      return const _Book();
    case 'age':
      return const _Age();
    case 'chance':
      return const _WordRow(words: ['一定', '可能', '不可能'], colors: [Color(0xFF66BB6A), Color(0xFFFFF59D), Color(0xFFB0BEC5)]);
    case 'materials':
      return const _WordRow(words: ['木頭', '布', '金屬'], colors: [Color(0xFFBCAAA4), Color(0xFF90CAF9), Color(0xFFB0BEC5)]);
    case 'experiment':
      return const _WordRow(words: ['看', '做', '記'], colors: [Color(0xFFFFE082), Color(0xFFFF8A65), Color(0xFFA5D6A7)]);
    case 'safe':
      return const _WordRow(words: ['停', '看', '聽'], colors: [Color(0xFFEF5350), Color(0xFFFFF59D), Color(0xFF90CAF9)]);
    default:
      return const SizedBox.shrink();
  }
}

class _Dots extends StatelessWidget {
  final int count;
  final Color color;
  final int crossed;

  const _Dots({
    required this.count,
    required this.color,
    this.crossed = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < count; i++)
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: i >= count - crossed ? const Color(0xFFE0E0E0) : color,
              shape: BoxShape.circle,
            ),
            child: i >= count - crossed
                ? const Text(
                    '×',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF6D4C41),
                    ),
                  )
                : null,
          ),
      ],
    );
  }
}


/// 1～10 點數／湊十：上方編號 1–10，下方示意 4＋6＝10。
class _CountTen extends StatelessWidget {
  const _CountTen();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            for (var n = 1; n <= 10; n++) _NumberDot(n),
          ],
        ),
        const SizedBox(height: 12),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Dots(count: 4, color: Color(0xFFFF8A65)),
            SizedBox(width: 8),
            Text(
              '+',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            SizedBox(width: 8),
            _Dots(count: 6, color: Color(0xFF42A5F5)),
            SizedBox(width: 8),
            Text(
              '= 10',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ],
    );
  }
}

class _NumberDot extends StatelessWidget {
  final int number;

  const _NumberDot(this.number);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Color(0xFFFF8A65),
        shape: BoxShape.circle,
      ),
      child: Text(
        '$number',
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _AddSub extends StatelessWidget {
  final bool showAdd;
  final bool showSub;

  const _AddSub({this.showAdd = true, this.showSub = true});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (showAdd) ...[
          const _Caption('5 + 3 = 8'),
          const SizedBox(height: 6),
          const _Dots(count: 8, color: Color(0xFFFF8A65)),
        ],
        if (showAdd && showSub) const SizedBox(height: 12),
        if (showSub) ...[
          const _Caption('8 - 3 = 5'),
          const SizedBox(height: 6),
          const _Dots(count: 8, color: Color(0xFF42A5F5), crossed: 3),
        ],
      ],
    );
  }
}

class _MulGrid extends StatelessWidget {
  final String label;

  const _MulGrid({this.label = '3 × 4 = 12'});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Caption(label),
        const SizedBox(height: 8),
        for (var r = 0; r < 3; r++) ...[
          const _Dots(count: 4, color: Color(0xFFFF8A65)),
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}

class _Share extends StatelessWidget {
  const _Share();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: _Group(name: '小安')),
        SizedBox(width: 8),
        Expanded(child: _Group(name: '阿樂')),
        SizedBox(width: 8),
        Expanded(child: _Group(name: '小南')),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  final String name;

  const _Group({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE0B2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          const _Dots(count: 4, color: Color(0xFF66BB6A)),
        ],
      ),
    );
  }
}

class _Place extends StatelessWidget {
  const _Place();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: _Column(title: '十', count: 2, color: Color(0xFFFF8A65))),
        SizedBox(width: 12),
        Expanded(child: _Column(title: '一', count: 3, color: Color(0xFF42A5F5))),
      ],
    );
  }
}

class _Column extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  const _Column({required this.title, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Caption(title),
        const SizedBox(height: 6),
        _Dots(count: count, color: color),
      ],
    );
  }
}

class _DecimalPlaces extends StatelessWidget {
  const _DecimalPlaces();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: _Digit(place: '個位', digit: '1')),
        _Caption('.'),
        Expanded(child: _Digit(place: '十分', digit: '2')),
        Expanded(child: _Digit(place: '百分', digit: '5')),
      ],
    );
  }
}

class _Digit extends StatelessWidget {
  final String place;
  final String digit;

  const _Digit({required this.place, required this.digit});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Caption(place),
        const SizedBox(height: 4),
        Text(digit, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
      ],
    );
  }
}

class _VerticalSum extends StatelessWidget {
  final List<String> lines;

  const _VerticalSum({required this.lines});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < lines.length; i++) ...[
          if (i == lines.length - 1)
            Container(
              width: 120,
              height: 3,
              margin: const EdgeInsets.symmetric(vertical: 4),
              color: const Color(0xFF6D4C41),
            ),
          Text(
            lines[i],
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              fontFamily: 'monospace',
              letterSpacing: 2,
            ),
          ),
        ],
      ],
    );
  }
}

class _NumberLine extends StatelessWidget {
  final List<String> marks;
  final int highlight;

  const _NumberLine({required this.marks, required this.highlight});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < marks.length; i++)
            Expanded(
              child: Column(
                children: [
                  if (i == highlight)
                    const Icon(Icons.arrow_downward_rounded, color: Color(0xFFEF6C00))
                  else
                    const SizedBox(height: 24),
                  Container(width: 3, height: 16, color: const Color(0xFF6D4C41)),
                  Text(
                    marks[i],
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      color: i == highlight ? const Color(0xFFEF6C00) : const Color(0xFF4E342E),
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

class _Clock extends StatelessWidget {
  final int hour;
  final int minute;
  final String label;

  const _Clock({required this.hour, required this.minute, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 120,
          height: 120,
          child: CustomPaint(
            painter: _ClockPainter(hour: hour, minute: minute),
          ),
        ),
        const SizedBox(height: 4),
        _Caption(label),
      ],
    );
  }
}

class _ClockPainter extends CustomPainter {
  final int hour;
  final int minute;

  const _ClockPainter({required this.hour, required this.minute});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 2;
    canvas.drawCircle(center, radius, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFF6D4C41)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    final tick = Paint()
      ..color = const Color(0xFF6D4C41)
      ..strokeWidth = 2;
    for (var i = 0; i < 12; i++) {
      final angle = -3.14159 / 2 + i * 3.14159 * 2 / 12;
      final inner = i % 3 == 0 ? radius - 12 : radius - 7;
      canvas.drawLine(
        center + Offset.fromDirection(angle, inner),
        center + Offset.fromDirection(angle, radius - 3),
        tick,
      );
    }
    final minuteAngle = -3.14159 / 2 + minute * 3.14159 * 2 / 60;
    final hourAngle =
        -3.14159 / 2 + (hour % 12) * 3.14159 * 2 / 12 + minute * 3.14159 * 2 / 720;
    canvas.drawLine(
      center,
      center + Offset.fromDirection(hourAngle, radius * 0.48),
      Paint()
        ..color = const Color(0xFFEF6C00)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      center,
      center + Offset.fromDirection(minuteAngle, radius * 0.72),
      Paint()
        ..color = const Color(0xFF1565C0)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, 4, Paint()..color = const Color(0xFF6D4C41));
  }

  @override
  bool shouldRepaint(covariant _ClockPainter oldDelegate) => false;
}

class _Calendar extends StatelessWidget {
  const _Calendar();

  @override
  Widget build(BuildContext context) {
    const days = ['日', '一', '二', '三', '四', '五', '六'];
    return Column(
      children: [
        const _Caption('三月'),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final day in days)
              Expanded(
                child: Text(
                  day,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var week = 0; week < 2; week++)
          Row(
            children: [
              for (var d = 0; d < 7; d++)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: week == 1 && d == 2
                          ? const Color(0xFFFF8A65)
                          : const Color(0xFFFFE0B2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${week * 7 + d + 1}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _Coins extends StatelessWidget {
  const _Coins();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _Coin(text: '10'),
        _Caption('+'),
        _Coin(text: '5'),
        _Caption('+'),
        _Coin(text: '1'),
        _Caption('= 16'),
      ],
    );
  }
}

class _Coin extends StatelessWidget {
  final String text;

  const _Coin({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFFFD54F),
        border: Border.all(color: const Color(0xFFF9A825), width: 3),
      ),
      child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
    );
  }
}

class _Ruler extends StatelessWidget {
  const _Ruler();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 6,
              child: Container(
                height: 28,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFFFF8A65),
                  borderRadius: BorderRadius.horizontal(left: Radius.circular(6)),
                ),
                child: const Text('6', style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ),
            Expanded(
              flex: 4,
              child: Container(
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFE0B2),
                  borderRadius: BorderRadius.horizontal(right: Radius.circular(6)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i <= 10; i++)
              Text('$i', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
          ],
        ),
        const _Caption('塗色到 6'),
      ],
    );
  }
}

class _CompareLength extends StatelessWidget {
  const _CompareLength();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Caption('左端靠齊'),
        SizedBox(height: 8),
        _LengthBar(label: '比較長', flex: 8, color: Color(0xFFFF8A65)),
        SizedBox(height: 8),
        _LengthBar(label: '比較短', flex: 5, color: Color(0xFF90CAF9)),
      ],
    );
  }
}

class _LengthBar extends StatelessWidget {
  final String label;
  final int flex;
  final Color color;

  const _LengthBar({
    required this.label,
    required this.flex,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 28,
          color: const Color(0xFF5D4037),
        ),
        Expanded(
          flex: flex,
          child: Container(
            height: 28,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.horizontal(right: Radius.circular(8)),
            ),
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
          ),
        ),
        Expanded(flex: 10 - flex, child: const SizedBox.shrink()),
      ],
    );
  }
}

class _InformalLength extends StatelessWidget {
  const _InformalLength();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 18,
          decoration: BoxDecoration(
            color: const Color(0xFF8D6E63),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: Container(
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFCC80),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFEF6C00), width: 2),
                  ),
                  child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        const _Caption('4 個積木長'),
      ],
    );
  }
}

class _Balance extends StatelessWidget {
  const _Balance();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: _Pan(label: '1 公斤', down: true)),
            SizedBox(width: 8),
            Expanded(child: _Pan(label: '500 公克', down: false)),
          ],
        ),
        Icon(Icons.change_history, color: Color(0xFF6D4C41)),
      ],
    );
  }
}

class _Pan extends StatelessWidget {
  final String label;
  final bool down;

  const _Pan({required this.label, required this.down});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: down ? 18 : 0, bottom: down ? 0 : 18),
      padding: const EdgeInsets.symmetric(vertical: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFFFE0B2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF6D4C41), width: 2),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
    );
  }
}

class _Cups extends StatelessWidget {
  const _Cups();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _Cup(fill: 1, label: '1 公升'),
        _Cup(fill: 0.5, label: '500 毫升'),
      ],
    );
  }
}

class _Cup extends StatelessWidget {
  final double fill;
  final String label;

  const _Cup({required this.fill, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 64,
          height: 80,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF6D4C41), width: 3),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: fill,
                widthFactor: 1,
                child: const ColoredBox(color: Color(0xFF42A5F5)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        _Caption(label),
      ],
    );
  }
}

class _AreaGrid extends StatelessWidget {
  const _AreaGrid();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var r = 0; r < 3; r++)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var c = 0; c < 4; c++)
                Container(
                  width: 36,
                  height: 36,
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFCC80),
                    border: Border.all(color: const Color(0xFFEF6C00), width: 2),
                  ),
                ),
            ],
          ),
        const SizedBox(height: 6),
        const _Caption('4 × 3 = 12'),
      ],
    );
  }
}

class _Angles extends StatelessWidget {
  const _Angles();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _AngleDraw(sweep: 0.6, label: '小角'),
        _AngleDraw(sweep: 1.57, label: '直角'),
        _AngleDraw(sweep: 2.4, label: '大角'),
      ],
    );
  }
}

class _AngleDraw extends StatelessWidget {
  final double sweep;
  final String label;

  const _AngleDraw({required this.sweep, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 72,
          height: 64,
          child: CustomPaint(painter: _AnglePainter(sweep)),
        ),
        _Caption(label),
      ],
    );
  }
}

class _AnglePainter extends CustomPainter {
  final double sweep;

  const _AnglePainter(this.sweep);

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(8, size.height - 6);
    final paint = Paint()
      ..color = const Color(0xFFEF6C00)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(origin, origin + const Offset(56, 0), paint);
    canvas.drawLine(origin, origin + Offset.fromDirection(-sweep, 52), paint);
  }

  @override
  bool shouldRepaint(covariant _AnglePainter oldDelegate) => oldDelegate.sweep != sweep;
}

class _Pie extends StatelessWidget {
  const _Pie();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        SizedBox(
          width: 120,
          height: 120,
          child: CustomPaint(painter: _PiePainter()),
        ),
        SizedBox(height: 4),
        _Caption('塗色是 1/4'),
      ],
    );
  }
}

class _PiePainter extends CustomPainter {
  const _PiePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawArc(rect, -1.5708, 1.5708, true, Paint()..color = const Color(0xFFFF8A65));
    canvas.drawArc(
      rect,
      0,
      4.7124,
      true,
      Paint()..color = const Color(0xFFFFF3E0),
    );
    canvas.drawCircle(
      size.center(Offset.zero),
      size.shortestSide / 2,
      Paint()
        ..color = const Color(0xFF6D4C41)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawLine(
      size.center(Offset.zero),
      Offset(size.width / 2, 0),
      Paint()
        ..color = const Color(0xFF6D4C41)
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      size.center(Offset.zero),
      Offset(size.width, size.height / 2),
      Paint()
        ..color = const Color(0xFF6D4C41)
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Shapes extends StatelessWidget {
  const _Shapes();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ShapeLabel(label: '三角', child: _Triangle()),
        _ShapeLabel(
          label: '正方',
          child: SizedBox(
            width: 56,
            height: 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xFF90CAF9),
                border: Border.fromBorderSide(BorderSide(color: Color(0xFF1565C0), width: 3)),
              ),
            ),
          ),
        ),
        _ShapeLabel(
          label: '圓',
          child: SizedBox(
            width: 56,
            height: 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xFFFFCC80),
                shape: BoxShape.circle,
                border: Border.fromBorderSide(BorderSide(color: Color(0xFFEF6C00), width: 3)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Triangle extends StatelessWidget {
  const _Triangle();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(64, 56),
      painter: _TrianglePainter(),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 2)
      ..lineTo(2, size.height - 2)
      ..lineTo(size.width - 2, size.height - 2)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFA5D6A7));
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF2E7D32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Solids extends StatelessWidget {
  const _Solids();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ShapeLabel(
          label: '方體',
          child: SizedBox(
            width: 48,
            height: 48,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xFF90CAF9),
                border: Border.fromBorderSide(BorderSide(color: Color(0xFF1565C0), width: 3)),
              ),
            ),
          ),
        ),
        _ShapeLabel(
          label: '圓柱',
          child: SizedBox(
            width: 48,
            height: 64,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xFFFFCC80),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24), bottom: Radius.circular(24)),
                border: Border.fromBorderSide(BorderSide(color: Color(0xFFEF6C00), width: 3)),
              ),
            ),
          ),
        ),
        _ShapeLabel(
          label: '球',
          child: SizedBox(
            width: 56,
            height: 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xFFA5D6A7),
                shape: BoxShape.circle,
                border: Border.fromBorderSide(BorderSide(color: Color(0xFF2E7D32), width: 3)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars();

  @override
  Widget build(BuildContext context) {
    const heights = [36.0, 72.0, 48.0];
    const names = ['蘋果', '香蕉', '橘子'];
    return SizedBox(
      height: 110,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 3; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: heights[i],
                    width: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF8A65),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(names[i], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Pattern extends StatelessWidget {
  const _Pattern();

  @override
  Widget build(BuildContext context) {
    const kinds = [true, false, true, false, true];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final circle in kinds)
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: circle ? const Color(0xFFFF8A65) : const Color(0xFF90CAF9),
              shape: circle ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: circle ? null : BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}

class _Percent extends StatelessWidget {
  const _Percent();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 10; i++)
              Expanded(
                child: Container(
                  height: 28,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: i < 4 ? const Color(0xFFFF8A65) : const Color(0xFFFFE0B2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        const _Caption('4 / 10 = 40%'),
      ],
    );
  }
}

class _TwoBars extends StatelessWidget {
  const _TwoBars();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _Len(label: '2', factor: 0.45),
        SizedBox(height: 8),
        _Len(label: '3', factor: 0.68),
      ],
    );
  }
}

class _Len extends StatelessWidget {
  final String label;
  final double factor;

  const _Len({required this.label, required this.factor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 24, child: _Caption(label)),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: factor,
              child: Container(
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFF42A5F5),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Speed extends StatelessWidget {
  const _Speed();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _Len(label: '慢', factor: 0.4),
        SizedBox(height: 8),
        _Len(label: '快', factor: 0.85),
        SizedBox(height: 4),
        _Caption('同樣 1 小時'),
      ],
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) {
    const labels = ['3', '+ 2', '5', '× 2', '10'];
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i.isOdd)
            const Icon(Icons.arrow_forward_rounded, size: 18, color: Color(0xFFEF6C00)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: i.isOdd ? const Color(0xFFFFE0B2) : const Color(0xFFFF8A65),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              labels[i],
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
          ),
        ],
      ],
    );
  }
}

class _Units extends StatelessWidget {
  const _Units();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ShapeLabel(label: '公尺', child: Icon(Icons.straighten, size: 40, color: Color(0xFFEF6C00))),
        _ShapeLabel(label: '公斤', child: Icon(Icons.fitness_center, size: 40, color: Color(0xFF1565C0))),
        _ShapeLabel(label: '公升', child: Icon(Icons.local_drink, size: 40, color: Color(0xFF2E7D32))),
      ],
    );
  }
}

class _Order extends StatelessWidget {
  const _Order();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: _Column(title: '少', count: 2, color: Color(0xFF90CAF9))),
        Expanded(child: _Column(title: '多', count: 5, color: Color(0xFFFF8A65))),
      ],
    );
  }
}

class _Lines extends StatelessWidget {
  const _Lines();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: Column(
            children: [
              _Caption('平行'),
              SizedBox(height: 8),
              _Bar(),
              SizedBox(height: 10),
              _Bar(),
            ],
          ),
        ),
        Expanded(
          child: Column(
            children: [
              _Caption('垂直'),
              SizedBox(
                height: 56,
                child: CustomPaint(painter: _CrossPainter()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar();

  @override
  Widget build(BuildContext context) {
    return Container(height: 4, color: const Color(0xFF1565C0));
  }
}

class _CrossPainter extends CustomPainter {
  const _CrossPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFEF6C00)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(8, size.height / 2), Offset(size.width - 8, size.height / 2), paint);
    canvas.drawLine(Offset(size.width / 2, 4), Offset(size.width / 2, size.height - 4), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Road extends StatelessWidget {
  const _Road();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF90A4AE),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Container(height: 4, color: const Color(0xFFFFF59D)),
        ),
        const SizedBox(height: 6),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _Caption('出發'),
            _Caption('1 公里'),
          ],
        ),
      ],
    );
  }
}

class _States extends StatelessWidget {
  const _States();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: _Tag(text: '冰', color: Color(0xFF90CAF9))),
        Icon(Icons.arrow_forward_rounded, color: Color(0xFFEF6C00)),
        Expanded(child: _Tag(text: '水', color: Color(0xFF42A5F5))),
        Icon(Icons.arrow_forward_rounded, color: Color(0xFFEF6C00)),
        Expanded(child: _Tag(text: '水蒸氣', color: Color(0xFFE0E0E0))),
      ],
    );
  }
}

class _Plant extends StatelessWidget {
  const _Plant();

  @override
  Widget build(BuildContext context) {
    const parts = ['花', '葉', '莖', '根'];
    const colors = [
      Color(0xFFF48FB1),
      Color(0xFF81C784),
      Color(0xFF66BB6A),
      Color(0xFF8D6E63),
    ];
    return Row(
      children: [
        for (var i = 0; i < parts.length; i++)
          Expanded(child: _Tag(text: parts[i], color: colors[i])),
      ],
    );
  }
}

class _Chain extends StatelessWidget {
  const _Chain();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: _Tag(text: '草', color: Color(0xFFA5D6A7))),
        Icon(Icons.arrow_forward_rounded, color: Color(0xFFEF6C00)),
        Expanded(child: _Tag(text: '兔', color: Color(0xFFFFCC80))),
        Icon(Icons.arrow_forward_rounded, color: Color(0xFFEF6C00)),
        Expanded(child: _Tag(text: '鷹', color: Color(0xFF90CAF9))),
      ],
    );
  }
}

class _Weather extends StatelessWidget {
  const _Weather();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ShapeLabel(label: '晴', child: Icon(Icons.wb_sunny, size: 42, color: Color(0xFFF9A825))),
        _ShapeLabel(label: '雲', child: Icon(Icons.cloud, size: 42, color: Color(0xFF90A4AE))),
        _ShapeLabel(label: '雨', child: Icon(Icons.water_drop, size: 42, color: Color(0xFF1E88E5))),
      ],
    );
  }
}

class _DayNight extends StatelessWidget {
  const _DayNight();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ShapeLabel(label: '白天', child: Icon(Icons.wb_sunny, size: 48, color: Color(0xFFF9A825))),
        _ShapeLabel(label: '夜晚', child: Icon(Icons.nightlight, size: 48, color: Color(0xFF5C6BC0))),
      ],
    );
  }
}

class _Magnet extends StatelessWidget {
  const _Magnet();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Pole(text: 'N', color: Color(0xFFEF5350)),
        _Pole(text: 'S', color: Color(0xFF42A5F5)),
        SizedBox(width: 16),
        _Pole(text: 'N', color: Color(0xFFEF5350)),
        _Pole(text: 'N', color: Color(0xFFEF5350)),
      ],
    );
  }
}

class _Pole extends StatelessWidget {
  final String text;
  final Color color;

  const _Pole({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
      ),
    );
  }
}

class _Circuit extends StatelessWidget {
  const _Circuit();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ShapeLabel(label: '電池', child: Icon(Icons.battery_charging_full, size: 40, color: Color(0xFF2E7D32))),
        Icon(Icons.horizontal_rule, color: Color(0xFF6D4C41)),
        _ShapeLabel(label: '燈泡', child: Icon(Icons.lightbulb, size: 40, color: Color(0xFFF9A825))),
      ],
    );
  }
}

class _Sound extends StatelessWidget {
  const _Sound();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.campaign, size: 40, color: Color(0xFFEF6C00)),
        SizedBox(width: 8),
        Icon(Icons.graphic_eq, size: 40, color: Color(0xFF1565C0)),
        SizedBox(width: 8),
        Icon(Icons.hearing, size: 40, color: Color(0xFF6D4C41)),
      ],
    );
  }
}

class _Light extends StatelessWidget {
  const _Light();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Icon(Icons.wb_sunny, size: 40, color: Color(0xFFF9A825)),
        Icon(Icons.arrow_forward_rounded, color: Color(0xFFEF6C00)),
        Icon(Icons.person, size: 40, color: Color(0xFF6D4C41)),
        Icon(Icons.arrow_forward_rounded, color: Color(0xFFEF6C00)),
        _Tag(text: '影子', color: Color(0xFFB0BEC5)),
      ],
    );
  }
}

class _Layers extends StatelessWidget {
  const _Layers();

  @override
  Widget build(BuildContext context) {
    const names = ['土壤', '岩石', '化石層'];
    const colors = [Color(0xFF8D6E63), Color(0xFFBCAAA4), Color(0xFFFFCC80)];
    return Column(
      children: [
        for (var i = 0; i < names.length; i++)
          Container(
            height: 32,
            margin: const EdgeInsets.only(bottom: 4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors[i],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(names[i], style: const TextStyle(fontWeight: FontWeight.w900)),
          ),
      ],
    );
  }
}

class _Lever extends StatelessWidget {
  const _Lever();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Row(
          children: [
            Expanded(child: _Tag(text: '重物', color: Color(0xFFFFCC80))),
            SizedBox(width: 40),
            Expanded(child: _Tag(text: '用力', color: Color(0xFF90CAF9))),
          ],
        ),
        SizedBox(height: 4),
        _Bar(),
        Icon(Icons.change_history, color: Color(0xFF6D4C41)),
        _Caption('支點'),
      ],
    );
  }
}

class _Thermo extends StatelessWidget {
  const _Thermo();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 28,
          height: 100,
          alignment: Alignment.bottomCenter,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF6D4C41), width: 3),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Container(
            width: 22,
            height: 62,
            decoration: const BoxDecoration(
              color: Color(0xFFEF5350),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(11)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        const _Caption('愈高愈熱'),
      ],
    );
  }
}

class _Ph extends StatelessWidget {
  const _Ph();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: _Tag(text: '酸', color: Color(0xFFFFF59D))),
        SizedBox(width: 12),
        Expanded(child: _Tag(text: '鹼', color: Color(0xFF80DEEA))),
      ],
    );
  }
}

class _Earth extends StatelessWidget {
  const _Earth();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: _Tag(text: '少用', color: Color(0xFFA5D6A7))),
        Icon(Icons.arrow_forward_rounded, color: Color(0xFF2E7D32)),
        Expanded(child: _Tag(text: '再用', color: Color(0xFF81C784))),
        Icon(Icons.arrow_forward_rounded, color: Color(0xFF2E7D32)),
        Expanded(child: _Tag(text: '回收', color: Color(0xFF66BB6A))),
      ],
    );
  }
}

class _Senses extends StatelessWidget {
  const _Senses();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ShapeLabel(label: '看', child: Icon(Icons.visibility, color: Color(0xFF1565C0))),
        _ShapeLabel(label: '聽', child: Icon(Icons.hearing, color: Color(0xFFEF6C00))),
        _ShapeLabel(label: '聞', child: Icon(Icons.air, color: Color(0xFF00897B))),
        _ShapeLabel(label: '摸', child: Icon(Icons.back_hand, color: Color(0xFF8D6E63))),
      ],
    );
  }
}

class _Homes extends StatelessWidget {
  const _Homes();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: _Tag(text: '水裡', color: Color(0xFF90CAF9))),
        SizedBox(width: 8),
        Expanded(child: _Tag(text: '陸上', color: Color(0xFFA5D6A7))),
        SizedBox(width: 8),
        Expanded(child: _Tag(text: '空中', color: Color(0xFFFFE082))),
      ],
    );
  }
}

class _People extends StatelessWidget {
  final int count;
  final String label;

  const _People({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var i = 0; i < count; i++)
              const Icon(Icons.person, size: 40, color: Color(0xFFEF6C00)),
          ],
        ),
        _Caption(label),
      ],
    );
  }
}

class _Compass extends StatelessWidget {
  const _Compass();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 120,
      child: Column(
        children: [
          _Caption('北'),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Caption('西'),
                SizedBox(width: 12),
                Icon(Icons.explore, size: 56, color: Color(0xFF1565C0)),
                SizedBox(width: 12),
                _Caption('東'),
              ],
            ),
          ),
          _Caption('南'),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline();

  @override
  Widget build(BuildContext context) {
    const labels = ['以前', '現在', '以後'];
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const Expanded(child: _Bar()),
          _Tag(text: labels[i], color: i == 1 ? const Color(0xFFFF8A65) : const Color(0xFFFFE0B2)),
        ],
      ],
    );
  }
}

class _Market extends StatelessWidget {
  const _Market();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _Coin(text: '10'),
        Icon(Icons.swap_horiz_rounded, color: Color(0xFFEF6C00)),
        _Tag(text: '物品', color: Color(0xFFFFCC80)),
      ],
    );
  }
}

class _Vote extends StatelessWidget {
  const _Vote();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Icon(Icons.person, size: 40, color: Color(0xFF90A4AE)),
        Icon(Icons.person, size: 48, color: Color(0xFFEF6C00)),
        Icon(Icons.person, size: 40, color: Color(0xFF90A4AE)),
      ],
    );
  }
}

class _Festival extends StatelessWidget {
  const _Festival();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _Tag(text: '燈', color: Color(0xFFFF8A65)),
        _Tag(text: '粽', color: Color(0xFFA5D6A7)),
        _Tag(text: '月', color: Color(0xFFFFF59D)),
      ],
    );
  }
}

class _Island extends StatelessWidget {
  const _Island();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 120,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFA5D6A7),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: const Color(0xFF1E88E5), width: 6),
          ),
          child: const Text('臺灣', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        ),
        const _Caption('北在上方'),
      ],
    );
  }
}

class _Colors extends StatelessWidget {
  const _Colors();

  @override
  Widget build(BuildContext context) {
    const names = ['紅', '黃', '藍', '綠'];
    const colors = [
      Color(0xFFEF5350),
      Color(0xFFFFEE58),
      Color(0xFF42A5F5),
      Color(0xFF66BB6A),
    ];
    return Row(
      children: [
        for (var i = 0; i < names.length; i++)
          Expanded(child: _Tag(text: names[i], color: colors[i])),
      ],
    );
  }
}

class _Food extends StatelessWidget {
  const _Food();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ShapeLabel(label: '蘋果', child: Icon(Icons.apple, size: 42, color: Color(0xFFE53935))),
        _Cup(fill: 0.7, label: '水'),
      ],
    );
  }
}

class _Animal extends StatelessWidget {
  const _Animal();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ShapeLabel(label: '貓', child: Icon(Icons.pets, size: 42, color: Color(0xFFEF6C00))),
        _ShapeLabel(label: '兔', child: Icon(Icons.cruelty_free, size: 42, color: Color(0xFF8D6E63))),
      ],
    );
  }
}

class _School extends StatelessWidget {
  const _School();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 140,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFFFE0B2),
            border: Border.all(color: const Color(0xFFEF6C00), width: 3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text('學校', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
        ),
        const SizedBox(height: 6),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _Caption('教室'),
            _Caption('同學'),
            _Caption('書包'),
          ],
        ),
      ],
    );
  }
}

class _Talk extends StatelessWidget {
  final String sentence;

  const _Talk({required this.sentence});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.person, size: 42, color: Color(0xFFEF6C00)),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEF6C00), width: 2),
            ),
            child: Text(
              sentence,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, height: 1.3),
            ),
          ),
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.directions_walk, size: 42, color: Color(0xFFEF6C00)),
        SizedBox(width: 8),
        Icon(Icons.arrow_forward_rounded, color: Color(0xFF6D4C41)),
        SizedBox(width: 8),
        Icon(Icons.pool, size: 42, color: Color(0xFF1E88E5)),
      ],
    );
  }
}

class _Moon extends StatelessWidget {
  const _Moon();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ShapeLabel(
          label: '滿月',
          child: SizedBox(
            width: 48,
            height: 48,
            child: DecoratedBox(
              decoration: BoxDecoration(color: Color(0xFFFFF59D), shape: BoxShape.circle),
            ),
          ),
        ),
        _ShapeLabel(label: '弦月', child: Icon(Icons.nightlight, size: 48, color: Color(0xFFF9A825))),
      ],
    );
  }
}

class _Book extends StatelessWidget {
  const _Book();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFF1565C0), width: 3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Caption('題目'),
          SizedBox(height: 6),
          _Bar(),
          SizedBox(height: 6),
          _Bar(),
        ],
      ),
    );
  }
}

class _Age extends StatelessWidget {
  const _Age();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.person, size: 48, color: Color(0xFFEF6C00)),
        SizedBox(width: 12),
        Text('8 歲', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
      ],
    );
  }
}

class _ShapeLabel extends StatelessWidget {
  final Widget child;
  final String label;

  const _ShapeLabel({required this.child, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        child,
        const SizedBox(height: 4),
        _Caption(label),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color color;

  const _Tag({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
      ),
    );
  }
}

class _WordRow extends StatelessWidget {
  final List<String> words;
  final List<Color> colors;

  const _WordRow({required this.words, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < words.length; i++) ...[
          if (i > 0) const Icon(Icons.arrow_forward_rounded, color: Color(0xFFEF6C00)),
          Expanded(child: _Tag(text: words[i], color: colors[i])),
        ],
      ],
    );
  }
}

class _Caption extends StatelessWidget {
  final String text;

  const _Caption(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
    );
  }
}
