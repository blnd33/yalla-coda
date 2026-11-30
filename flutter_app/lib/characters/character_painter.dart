import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'crew.dart';

enum Mood { idle, happy, sad }

/// Draws one Coda Crew character as a glossy, toy-like "mochi" creature.
///
/// All coordinates are fractions of the square canvas, so the same drawing
/// works from a 20px board token up to a 200px hero.
class CharacterPainter extends CustomPainter {
  final Species species;
  final Color color;

  /// 1 = eyes open, 0 = closed (blink).
  final double eyeOpen;

  /// 0..1 vertical hop of the body (the ground shadow stays put).
  final double lift;

  /// Horizontal squash/stretch: >1 = wider and shorter.
  final double squash;

  /// -1..1 where the pupils look.
  final double look;
  final Mood mood;

  /// Draw a soft shadow on the ground.
  final bool shadow;

  /// Skip fine details (whiskers, sparkles) for tiny sizes.
  final bool simple;

  const CharacterPainter({
    required this.species,
    required this.color,
    this.eyeOpen = 1,
    this.lift = 0,
    this.squash = 1,
    this.look = 0,
    this.mood = Mood.idle,
    this.shadow = true,
    this.simple = false,
  });

  static Color shade(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness((hsl.lightness + amount).clamp(0.0, 1.0))
        .toColor();
  }

  static const _ink = Color(0xFF221A45);
  static const _blush = Color(0xFFFF6F91);
  static const _cream = Color(0xFFFFF4E2);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final fill = Paint()..isAntiAlias = true;
    final outlineColor = shade(color, -0.34);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.034
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = outlineColor;

    // Ground shadow (does not move with the hop).
    if (shadow) {
      final w = 0.62 - lift * 0.18;
      canvas.drawOval(
        Rect.fromCenter(center: p(0.5, 0.955), width: w * s, height: 0.07 * s),
        fill..color = Colors.black.withValues(alpha: 0.28 - lift * 0.12),
      );
    }

    canvas.save();
    // Hop + squash around the feet.
    canvas.translate(0, -lift * 0.12 * s);
    canvas.translate(0.5 * s, 0.94 * s);
    canvas.scale(squash, 2 - squash);
    canvas.translate(-0.5 * s, -0.94 * s);

    _behindBody(canvas, s, p, fill, outline);

    // ---- body -----------------------------------------------------------
    final isRobot = species == Species.robot;
    final body = RRect.fromLTRBAndCorners(
      0.13 * s,
      0.27 * s,
      0.87 * s,
      0.94 * s,
      topLeft: Radius.elliptical(
        (isRobot ? 0.2 : 0.37) * s,
        (isRobot ? 0.2 : 0.35) * s,
      ),
      topRight: Radius.elliptical(
        (isRobot ? 0.2 : 0.37) * s,
        (isRobot ? 0.2 : 0.35) * s,
      ),
      bottomLeft: Radius.elliptical(0.3 * s, 0.24 * s),
      bottomRight: Radius.elliptical(0.3 * s, 0.24 * s),
    );
    fill.color =
        Colors.white; // shaders inherit the paint's alpha - keep it opaque
    fill.shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [shade(color, 0.14), color, shade(color, -0.12)],
      stops: const [0, 0.5, 1],
    ).createShader(body.outerRect);
    canvas.drawRRect(body, fill);
    fill.shader = null;

    _belly(canvas, s, p, fill, outline);
    canvas.drawRRect(body, outline);

    // Glossy highlight - the "toy" look.
    canvas.save();
    canvas.translate(0.3 * s, 0.37 * s);
    canvas.rotate(-0.55);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 0.17 * s, height: 0.075 * s),
      fill..color = Colors.white.withValues(alpha: 0.42),
    );
    canvas.restore();

    _face(canvas, s, p, fill, outline);
    _onTop(canvas, s, p, fill, outline);

    canvas.restore();
  }

  // Ears, manes, antennas - everything that sits behind the body.
  void _behindBody(
    Canvas canvas,
    double s,
    Offset Function(double, double) p,
    Paint fill,
    Paint outline,
  ) {
    switch (species) {
      case Species.fox:
      case Species.cat:
        final tall = species == Species.fox ? 0.05 : 0.11;
        for (final side in [-1.0, 1.0]) {
          final cx = 0.5 + side * 0.22;
          final ear = Path()
            ..moveTo(p(cx - side * 0.17, 0.4).dx, p(0, 0.4).dy)
            ..quadraticBezierTo(
              p(cx - side * 0.04, tall).dx,
              p(0, tall).dy,
              p(cx + side * 0.08, tall).dx,
              p(0, tall + 0.01).dy,
            )
            ..quadraticBezierTo(
              p(cx + side * 0.12, 0.2).dx,
              p(0, 0.2).dy,
              p(cx + side * 0.13, 0.36).dx,
              p(0, 0.36).dy,
            )
            ..close();
          canvas.drawPath(ear, fill..color = color);
          canvas.drawPath(ear, outline);
          final inner = Path()
            ..moveTo(p(cx - side * 0.08, 0.36).dx, p(0, 0.36).dy)
            ..lineTo(p(cx + side * 0.05, tall + 0.08).dx, p(0, tall + 0.08).dy)
            ..lineTo(p(cx + side * 0.07, 0.34).dx, p(0, 0.34).dy)
            ..close();
          canvas.drawPath(
            inner,
            fill
              ..color = species == Species.fox
                  ? _ink.withValues(alpha: 0.75)
                  : _blush,
          );
        }
      case Species.panda:
        for (final x in [0.23, 0.77]) {
          canvas.drawCircle(p(x, 0.29), 0.105 * s, fill..color = _ink);
        }
      case Species.lion:
        final mane = shade(color, -0.2);
        for (var i = 0; i < 14; i++) {
          final a = i * 2 * pi / 14;
          canvas.drawCircle(
            p(0.5 + cos(a) * 0.36, 0.58 + sin(a) * 0.34),
            0.12 * s,
            fill..color = mane,
          );
        }
        for (final x in [0.3, 0.7]) {
          canvas.drawCircle(p(x, 0.3), 0.075 * s, fill..color = color);
          canvas.drawCircle(p(x, 0.3), 0.075 * s, outline);
        }
      case Species.owl:
        for (final side in [-1.0, 1.0]) {
          final tuft = Path()
            ..moveTo(p(0.5 + side * 0.18, 0.31).dx, p(0, 0.31).dy)
            ..lineTo(p(0.5 + side * 0.37, 0.12).dx, p(0, 0.12).dy)
            ..lineTo(p(0.5 + side * 0.34, 0.37).dx, p(0, 0.37).dy)
            ..close();
          canvas.drawPath(tuft, fill..color = shade(color, -0.1));
          canvas.drawPath(tuft, outline);
        }
      case Species.robot:
        canvas.drawLine(p(0.5, 0.28), p(0.5, 0.11), outline);
        canvas.drawCircle(
          p(0.5, 0.09),
          0.055 * s,
          fill..color = const Color(0xFFFF5E7E),
        );
        canvas.drawCircle(p(0.5, 0.09), 0.055 * s, outline);
        if (!simple) {
          canvas.drawCircle(
            p(0.485, 0.075),
            0.017 * s,
            fill..color = Colors.white,
          );
        }
        for (final x in [0.085, 0.915]) {
          final r = RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: p(x, 0.56),
              width: 0.09 * s,
              height: 0.2 * s,
            ),
            Radius.circular(0.04 * s),
          );
          canvas.drawRRect(r, fill..color = shade(color, -0.15));
          canvas.drawRRect(r, outline);
        }
      case Species.alien:
        for (final side in [-1.0, 1.0]) {
          final stalk = Path()
            ..moveTo(p(0.5 + side * 0.12, 0.3).dx, p(0, 0.3).dy)
            ..quadraticBezierTo(
              p(0.5 + side * 0.16, 0.14).dx,
              p(0, 0.14).dy,
              p(0.5 + side * 0.28, 0.08).dx,
              p(0, 0.08).dy,
            );
          canvas.drawPath(stalk, outline);
          canvas.drawCircle(
            p(0.5 + side * 0.28, 0.08),
            0.05 * s,
            fill..color = const Color(0xFFFF5EC8),
          );
          canvas.drawCircle(p(0.5 + side * 0.28, 0.08), 0.05 * s, outline);
        }
      case Species.frog:
        break; // eye bumps are drawn on top of the body
    }
  }

  void _belly(
    Canvas canvas,
    double s,
    Offset Function(double, double) p,
    Paint fill,
    Paint outline,
  ) {
    switch (species) {
      case Species.fox:
        final muzzle = Path()
          ..moveTo(p(0.14, 0.6).dx, p(0, 0.6).dy)
          ..quadraticBezierTo(
            p(0.5, 0.86).dx,
            p(0, 0.86).dy,
            p(0.86, 0.6).dx,
            p(0, 0.6).dy,
          )
          ..lineTo(p(0.86, 0.94).dx, p(0, 0.94).dy)
          ..lineTo(p(0.14, 0.94).dx, p(0, 0.94).dy)
          ..close();
        canvas.save();
        canvas.clipRRect(
          RRect.fromLTRBR(
            0.13 * s,
            0.27 * s,
            0.87 * s,
            0.94 * s,
            Radius.circular(0.3 * s),
          ),
        );
        canvas.drawPath(muzzle, fill..color = _cream);
        canvas.restore();
      case Species.cat:
      case Species.frog:
      case Species.owl:
        canvas.drawOval(
          Rect.fromCenter(
            center: p(0.5, 0.8),
            width: 0.42 * s,
            height: 0.26 * s,
          ),
          fill..color = shade(color, 0.2).withValues(alpha: 0.9),
        );
        if (species == Species.owl && !simple) {
          final feather = Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.018
            ..strokeCap = StrokeCap.round
            ..color = shade(color, -0.1);
          for (final (x, y) in const [
            (0.44, 0.77),
            (0.56, 0.77),
            (0.5, 0.84),
          ]) {
            canvas.drawArc(
              Rect.fromCenter(
                center: p(x, y),
                width: 0.07 * s,
                height: 0.05 * s,
              ),
              0.2,
              pi - 0.4,
              false,
              feather,
            );
          }
        }
      case Species.lion:
        canvas.drawOval(
          Rect.fromCenter(
            center: p(0.5, 0.71),
            width: 0.36 * s,
            height: 0.2 * s,
          ),
          fill..color = _cream,
        );
      case Species.robot:
        final panel = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: p(0.5, 0.82),
            width: 0.34 * s,
            height: 0.13 * s,
          ),
          Radius.circular(0.04 * s),
        );
        canvas.drawRRect(panel, fill..color = shade(color, -0.22));
        if (!simple) {
          const lights = [
            Color(0xFFFF5E7E),
            Color(0xFFFFC23D),
            Color(0xFF4ADE80),
          ];
          for (var i = 0; i < 3; i++) {
            canvas.drawCircle(
              p(0.41 + i * 0.09, 0.82),
              0.025 * s,
              fill..color = lights[i],
            );
          }
        }
      case Species.alien:
        if (!simple) {
          for (final (x, y, r) in const [
            (0.28, 0.8, 0.03),
            (0.7, 0.84, 0.022),
            (0.76, 0.4, 0.025),
          ]) {
            canvas.drawCircle(
              p(x, y),
              r * s,
              fill..color = shade(color, -0.12),
            );
          }
        }
      case Species.panda:
        break;
    }
  }

  void _face(
    Canvas canvas,
    double s,
    Offset Function(double, double) p,
    Paint fill,
    Paint outline,
  ) {
    final eyeY = switch (species) {
      Species.frog => 0.3,
      Species.robot => 0.51,
      _ => 0.53,
    };
    final eyeDx = species == Species.frog ? 0.19 : 0.15;
    final open = mood == Mood.sad ? eyeOpen * 0.55 : eyeOpen;

    // Frog eye bumps
    if (species == Species.frog) {
      for (final side in [-1.0, 1.0]) {
        final c = p(0.5 + side * eyeDx, eyeY);
        canvas.drawCircle(c, 0.15 * s, fill..color = color);
        canvas.drawCircle(c, 0.15 * s, outline);
      }
    }

    // Robot visor
    if (species == Species.robot) {
      final visor = RRect.fromRectAndRadius(
        Rect.fromLTRB(0.22 * s, 0.4 * s, 0.78 * s, 0.63 * s),
        Radius.circular(0.09 * s),
      );
      canvas.drawRRect(visor, fill..color = _ink);
      for (final side in [-1.0, 1.0]) {
        final c = p(0.5 + side * 0.13 + look * 0.025, 0.515);
        final glow = mood == Mood.sad
            ? const Color(0xFF7FA7FF)
            : const Color(0xFF5EF6FF);
        if (mood == Mood.happy) {
          final arc = Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.04
            ..strokeCap = StrokeCap.round
            ..color = glow;
          canvas.drawArc(
            Rect.fromCenter(
              center: c + Offset(0, 0.02 * s),
              width: 0.12 * s,
              height: 0.09 * s,
            ),
            pi,
            pi,
            false,
            arc,
          );
        } else {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: c,
                width: 0.1 * s,
                height: max(0.012, 0.11 * open) * s,
              ),
              Radius.circular(0.04 * s),
            ),
            fill..color = glow,
          );
        }
      }
      // Speaker grill mouth
      final grill = Paint()
        ..strokeWidth = s * 0.022
        ..strokeCap = StrokeCap.round
        ..color = shade(color, -0.35);
      for (var i = 0; i < 3; i++) {
        final x = 0.43 + i * 0.07;
        canvas.drawLine(
          p(x, 0.69),
          p(x, mood == Mood.happy ? 0.74 : 0.715),
          grill,
        );
      }
      return;
    }

    // Panda eye patches
    if (species == Species.panda) {
      for (final side in [-1.0, 1.0]) {
        canvas.save();
        canvas.translate(
          p(0.5 + side * eyeDx, eyeY + 0.01).dx,
          p(0, eyeY + 0.01).dy,
        );
        canvas.rotate(side * 0.5);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: 0.16 * s,
            height: 0.21 * s,
          ),
          fill..color = _ink,
        );
        canvas.restore();
      }
    }

    // Owl eye discs
    if (species == Species.owl) {
      for (final side in [-1.0, 1.0]) {
        canvas.drawCircle(
          p(0.5 + side * eyeDx, eyeY),
          0.135 * s,
          fill..color = shade(color, 0.26),
        );
      }
    }

    // Eyes
    for (final side in [-1.0, 1.0]) {
      final c = p(0.5 + side * eyeDx, eyeY);
      if (mood == Mood.happy && species != Species.alien) {
        // ^ ^ happy eyes
        final arc = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.038
          ..strokeCap = StrokeCap.round
          ..color = species == Species.panda ? Colors.white : _ink;
        canvas.drawArc(
          Rect.fromCenter(
            center: c + Offset(0, 0.02 * s),
            width: 0.11 * s,
            height: 0.1 * s,
          ),
          pi + 0.2,
          pi - 0.4,
          false,
          arc,
        );
        continue;
      }
      if (species == Species.alien) {
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(side * 0.45);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: 0.15 * s,
            height: max(0.02, 0.21 * open) * s,
          ),
          fill..color = _ink,
        );
        canvas.restore();
        if (!simple && open > 0.3) {
          canvas.drawCircle(
            c + Offset((-0.025 + look * 0.02) * s, -0.035 * s),
            0.025 * s,
            fill..color = Colors.white,
          );
        }
        continue;
      }
      final w = 0.15 * s;
      final h = max(0.015, 0.18 * open) * s;
      canvas.drawOval(
        Rect.fromCenter(center: c, width: w, height: h),
        fill..color = Colors.white,
      );
      if (open > 0.25) {
        final pc = c + Offset(look * 0.025 * s, 0.01 * s);
        canvas.drawCircle(pc, min(0.052 * s, h * 0.42), fill..color = _ink);
        if (!simple) {
          canvas.drawCircle(
            pc + Offset(-0.017 * s, -0.02 * s),
            0.018 * s,
            fill..color = Colors.white,
          );
        }
      }
    }

    // Cheeks
    if (species != Species.frog) {
      for (final side in [-1.0, 1.0]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: p(0.5 + side * 0.25, 0.65),
            width: 0.1 * s,
            height: 0.055 * s,
          ),
          fill..color = _blush.withValues(alpha: 0.55),
        );
      }
    }

    // Nose / beak
    if (species == Species.owl) {
      final beak = Path()
        ..moveTo(p(0.46, 0.6).dx, p(0, 0.6).dy)
        ..lineTo(p(0.54, 0.6).dx, p(0, 0.6).dy)
        ..lineTo(p(0.5, 0.69).dx, p(0, 0.69).dy)
        ..close();
      canvas.drawPath(beak, fill..color = const Color(0xFFFFB938));
      canvas.drawPath(beak, outline..strokeWidth = s * 0.02);
      outline.strokeWidth = s * 0.034;
    } else if (species != Species.frog && species != Species.alien) {
      canvas.drawOval(
        Rect.fromCenter(
          center: p(0.5, 0.615),
          width: 0.07 * s,
          height: 0.045 * s,
        ),
        fill..color = species == Species.cat ? const Color(0xFFFF5E8A) : _ink,
      );
    }

    // Mouth
    final mouth = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.028
      ..strokeCap = StrokeCap.round
      ..color = _ink;
    final my = species == Species.frog ? 0.62 : 0.68;
    if (species == Species.owl) {
      // beak is enough
    } else if (mood == Mood.happy) {
      final w = species == Species.frog ? 0.3 : 0.17;
      final open = Path()
        ..moveTo(p(0.5 - w / 2, my - 0.01).dx, p(0, my - 0.01).dy)
        ..quadraticBezierTo(
          p(0.5, my + 0.15).dx,
          p(0, my + 0.15).dy,
          p(0.5 + w / 2, my - 0.01).dx,
          p(0, my - 0.01).dy,
        )
        ..close();
      canvas.drawPath(open, fill..color = const Color(0xFF6B1B3A));
      canvas.save();
      canvas.clipPath(open);
      canvas.drawCircle(
        p(0.5, my + 0.1),
        0.06 * s,
        fill..color = const Color(0xFFFF6F91),
      );
      canvas.restore();
    } else if (mood == Mood.sad) {
      canvas.drawArc(
        Rect.fromCenter(
          center: p(0.5, my + 0.05),
          width: 0.12 * s,
          height: 0.07 * s,
        ),
        pi + 0.3,
        pi - 0.6,
        false,
        mouth,
      );
    } else if (species == Species.fox ||
        species == Species.cat ||
        species == Species.lion) {
      // little "w" mouth
      canvas.drawArc(
        Rect.fromCenter(
          center: p(0.465, my - 0.01),
          width: 0.07 * s,
          height: 0.06 * s,
        ),
        0.2,
        pi - 0.4,
        false,
        mouth,
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: p(0.535, my - 0.01),
          width: 0.07 * s,
          height: 0.06 * s,
        ),
        0.2,
        pi - 0.4,
        false,
        mouth,
      );
    } else {
      final w = species == Species.frog ? 0.3 : 0.12;
      canvas.drawArc(
        Rect.fromCenter(
          center: p(0.5, my - 0.02),
          width: w * s,
          height: 0.07 * s,
        ),
        0.25,
        pi - 0.5,
        false,
        mouth,
      );
    }

    // Whiskers
    if (!simple && (species == Species.cat || species == Species.fox)) {
      final wh = Paint()
        ..strokeWidth = s * 0.012
        ..strokeCap = StrokeCap.round
        ..color = _ink.withValues(alpha: 0.6);
      for (final side in [-1.0, 1.0]) {
        canvas.drawLine(
          p(0.5 + side * 0.3, 0.6),
          p(0.5 + side * 0.44, 0.57),
          wh,
        );
        canvas.drawLine(
          p(0.5 + side * 0.3, 0.64),
          p(0.5 + side * 0.44, 0.65),
          wh,
        );
      }
    }
  }

  void _onTop(
    Canvas canvas,
    double s,
    Offset Function(double, double) p,
    Paint fill,
    Paint outline,
  ) {
    if (species == Species.lion && !simple) {
      // tiny crown - the king of the board
      final crown = Path()
        ..moveTo(p(0.4, 0.27).dx, p(0, 0.27).dy)
        ..lineTo(p(0.4, 0.17).dx, p(0, 0.17).dy)
        ..lineTo(p(0.45, 0.22).dx, p(0, 0.22).dy)
        ..lineTo(p(0.5, 0.14).dx, p(0, 0.14).dy)
        ..lineTo(p(0.55, 0.22).dx, p(0, 0.22).dy)
        ..lineTo(p(0.6, 0.17).dx, p(0, 0.17).dy)
        ..lineTo(p(0.6, 0.27).dx, p(0, 0.27).dy)
        ..close();
      canvas.drawPath(crown, fill..color = const Color(0xFFFFE066));
      canvas.drawPath(crown, outline..strokeWidth = s * 0.022);
      outline.strokeWidth = s * 0.034;
    }
  }

  @override
  bool shouldRepaint(CharacterPainter o) =>
      o.species != species ||
      o.color != color ||
      o.eyeOpen != eyeOpen ||
      o.lift != lift ||
      o.squash != squash ||
      o.look != look ||
      o.mood != mood ||
      o.shadow != shadow ||
      o.simple != simple;
}
