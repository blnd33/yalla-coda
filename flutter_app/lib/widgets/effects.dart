import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// One-shot "poof" of particles (used when a token is captured).
class Burst extends StatelessWidget {
  final Color color;
  final double size;
  const Burst({super.key, required this.color, this.size = 80});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 750),
        builder: (context, t, _) => CustomPaint(
          size: Size.square(size),
          painter: _BurstPainter(t, color),
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  final double t;
  final Color color;
  _BurstPainter(this.t, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final e = Curves.easeOutCubic.transform(t);
    final fade = (1 - t).clamp(0.0, 1.0);
    canvas.drawCircle(
      c,
      size.width * 0.5 * e,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * fade
        ..color = Colors.white.withValues(alpha: fade),
    );
    for (var i = 0; i < 12; i++) {
      final a = i * 2 * pi / 12 + 0.3;
      final d = size.width * 0.48 * e;
      canvas.drawCircle(
        c + Offset(cos(a) * d, sin(a) * d),
        (i.isEven ? 5 : 3.5) * fade + 0.5,
        Paint()
          ..color = (i % 3 == 0 ? Colors.white : color).withValues(alpha: fade),
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}

/// Endless confetti rain (for the victory screen).
class Confetti extends StatefulWidget {
  const Confetti({super.key});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(painter: _ConfettiPainter(_c), size: Size.infinite),
    ),
  );
}

class _ConfettiPainter extends CustomPainter {
  final Animation<double> t;
  final List<List<double>> _bits;

  _ConfettiPainter(this.t) : _bits = _make(), super(repaint: t);

  static List<List<double>> _make() {
    final r = Random(3);
    return List.generate(
      90,
      (_) => [
        r.nextDouble(),
        r.nextDouble(),
        0.6 + r.nextDouble(),
        r.nextDouble() * 6,
        r.nextDouble(),
      ],
    );
  }

  static const _colors = [
    YC.aqua,
    YC.violet,
    YC.coral,
    YC.sunny,
    Colors.white,
    Color(0xFF6BF0A0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < _bits.length; i++) {
      final b = _bits[i];
      final y = ((b[1] + t.value * b[2]) % 1.0) * (size.height + 40) - 20;
      final x = b[0] * size.width + sin(t.value * 2 * pi * 2 + b[3]) * 18;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t.value * 2 * pi * (b[2] * 3) + b[3]);
      final w = 6 + b[4] * 6;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: w, height: w * 0.5),
          const Radius.circular(2),
        ),
        Paint()..color = _colors[i % _colors.length],
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}
