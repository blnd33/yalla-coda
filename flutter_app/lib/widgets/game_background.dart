import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Deep night gradient with slowly drifting board-game shapes
/// (dice, stars, pawns, rings). Used behind every screen.
class GameBackground extends StatefulWidget {
  final Widget child;
  final bool intense;
  const GameBackground({super.key, required this.child, this.intense = false});

  @override
  State<GameBackground> createState() => _GameBackgroundState();
}

class _GameBackgroundState extends State<GameBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: YC.bgGradient),
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _FloatPainter(_c, widget.intense ? 1.7 : 1),
              ),
            ),
          ),
          Positioned.fill(child: widget.child),
        ],
      ),
    );
  }
}

class _Shape {
  final int kind; // 0 die, 1 star, 2 ring, 3 pawn, 4 plus
  final double x, y, size, speed, spin, phase;
  final Color color;
  _Shape(
    this.kind,
    this.x,
    this.y,
    this.size,
    this.speed,
    this.spin,
    this.phase,
    this.color,
  );
}

class _FloatPainter extends CustomPainter {
  final Animation<double> t;
  final double intensity;
  late final List<_Shape> _shapes;

  _FloatPainter(this.t, this.intensity) : super(repaint: t) {
    final r = Random(7);
    _shapes = List.generate(
      18,
      (i) => _Shape(
        i % 5,
        r.nextDouble(),
        r.nextDouble(),
        14 + r.nextDouble() * 26,
        0.6 + r.nextDouble() * 1.4,
        (r.nextDouble() - 0.5) * 6,
        r.nextDouble() * 2 * pi,
        YC.seatColors[i % 4],
      ),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Soft coloured glows
    void glow(Offset c, double r, Color color) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    final wob = sin(t.value * 2 * pi);
    glow(
      Offset(size.width * (0.1 + wob * 0.05), size.height * 0.12),
      size.width * 0.8,
      YC.aqua,
    );
    glow(
      Offset(size.width * (0.95 - wob * 0.05), size.height * 0.7),
      size.width * 0.9,
      YC.violet,
    );
    glow(
      Offset(size.width * 0.4, size.height * 1.05),
      size.width * 0.6,
      YC.coral,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round;
    for (final s in _shapes) {
      final y = ((s.y - t.value * s.speed) % 1.0) * (size.height + 80) - 40;
      final x = s.x * size.width + sin(t.value * 2 * pi * 2 + s.phase) * 14;
      final a = (0.13 * intensity).clamp(0.0, 0.35);
      paint.color = s.color.withValues(alpha: a);
      final fill = Paint()..color = s.color.withValues(alpha: a * 0.9);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t.value * s.spin + s.phase);
      final h = s.size / 2;
      switch (s.kind) {
        case 0:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCircle(center: Offset.zero, radius: h),
              Radius.circular(h * 0.35),
            ),
            paint,
          );
          canvas.drawCircle(Offset(-h * 0.4, -h * 0.4), h * 0.14, fill);
          canvas.drawCircle(Offset.zero, h * 0.14, fill);
          canvas.drawCircle(Offset(h * 0.4, h * 0.4), h * 0.14, fill);
        case 1:
          final path = Path();
          for (var i = 0; i < 10; i++) {
            final rr = i.isEven ? h : h * 0.45;
            final ang = -pi / 2 + i * pi / 5;
            final pt = Offset(cos(ang) * rr, sin(ang) * rr);
            i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
          }
          canvas.drawPath(path..close(), fill);
        case 2:
          canvas.drawCircle(Offset.zero, h * 0.8, paint);
        case 3:
          canvas.drawCircle(Offset(0, -h * 0.45), h * 0.32, fill);
          final body = Path()
            ..moveTo(-h * 0.5, h * 0.7)
            ..quadraticBezierTo(0, -h * 0.6, h * 0.5, h * 0.7)
            ..close();
          canvas.drawPath(body, fill);
        default:
          canvas.drawLine(Offset(-h * 0.5, 0), Offset(h * 0.5, 0), paint);
          canvas.drawLine(Offset(0, -h * 0.5), Offset(0, h * 0.5), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_FloatPainter old) => false;
}
