import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../characters/character_view.dart';
import '../characters/crew.dart';
import '../theme.dart';

/// Frosted glass panel.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? tint;

  /// Opaque version for dialogs and overlays that sit on busy content.
  final bool solid;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 26,
    this.tint,
    this.solid = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: solid
              ? [
                  Color.lerp(YC.surfaceHigh, tint ?? YC.surfaceHigh, 0.18)!,
                  const Color(0xFF15103A),
                ]
              : [
                  (tint ?? Colors.white).withValues(alpha: 0.13),
                  (tint ?? Colors.white).withValues(alpha: 0.04),
                ],
        ),
        border: Border.all(
          color: solid && tint != null
              ? tint!.withValues(alpha: 0.6)
              : YC.glassBorder,
          width: solid ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// The player's character inside a glowing ring.
class AvatarBadge extends StatelessWidget {
  final String avatar;
  final double size;
  final Color ring;
  final bool animate;

  const AvatarBadge({
    super.key,
    required this.avatar,
    this.size = 56,
    this.ring = YC.aqua,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [YC.surfaceHigh, YC.ink]),
        border: Border.all(color: ring, width: size * 0.05),
        boxShadow: [
          BoxShadow(
            color: ring.withValues(alpha: 0.45),
            blurRadius: size * 0.3,
          ),
        ],
      ),
      child: ClipOval(
        child: Padding(
          padding: EdgeInsets.only(top: size * 0.12),
          child: CharacterView(
            member: Crew.byKey(avatar),
            size: size * 0.86,
            shadow: false,
            animate: animate,
          ),
        ),
      ),
    );
  }
}

/// Pill showing a coin or gem balance; the number counts up/down when it changes.
class CurrencyChip extends StatelessWidget {
  final bool gems;
  final int amount;
  final bool compact;
  final VoidCallback? onAdd;

  const CurrencyChip.coins(
    this.amount, {
    super.key,
    this.compact = false,
    this.onAdd,
  }) : gems = false;
  const CurrencyChip.gems(
    this.amount, {
    super.key,
    this.compact = false,
    this.onAdd,
  }) : gems = true;

  @override
  Widget build(BuildContext context) {
    final color = gems ? YC.gem : YC.coin;
    return Container(
      padding: EdgeInsets.fromLTRB(5, 5, onAdd != null ? 5 : 14, 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          gems ? const GemIcon(size: 24) : const CoinIcon(size: 24),
          const SizedBox(width: 7),
          TweenAnimationBuilder<double>(
            tween: Tween(end: amount.toDouble()),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => Text(
              compact ? fmtCompact(v.round()) : fmtNum(v.round()),
              style: YC.display(16, color: color),
            ),
          ),
          if (onAdd != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onAdd,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6BF0A0), Color(0xFF22B26A)],
                  ),
                  border: Border.all(color: Colors.white54),
                ),
                child: const Icon(
                  Icons.add_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Shiny gold coin.
class CoinIcon extends StatelessWidget {
  final double size;
  const CoinIcon({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _CoinPainter()),
  );
}

class _CoinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFC98A12));
    canvas.drawCircle(
      c.translate(0, -r * 0.08),
      r * 0.92,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF1A6), Color(0xFFFFC72C), Color(0xFFF2A30F)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c.translate(0, -r * 0.08),
      r * 0.6,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.12
        ..color = const Color(0xFFE59A0C).withValues(alpha: 0.7),
    );
    // star
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final rr = i.isEven ? r * 0.36 : r * 0.16;
      final a = -pi / 2 + i * pi / 5;
      final p = c.translate(cos(a) * rr, sin(a) * rr - r * 0.08);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path..close(), Paint()..color = const Color(0xFFFFF6C9));
  }

  @override
  bool shouldRepaint(_CoinPainter old) => false;
}

/// Faceted purple gem.
class GemIcon extends StatelessWidget {
  final double size;
  const GemIcon({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _GemPainter()),
  );
}

class _GemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Offset p(double x, double y) => Offset(x * w, y * h);
    final outline = Path()
      ..moveTo(p(0.25, 0.14).dx, p(0, 0.14).dy)
      ..lineTo(p(0.75, 0.14).dx, p(0, 0.14).dy)
      ..lineTo(p(0.98, 0.4).dx, p(0, 0.4).dy)
      ..lineTo(p(0.5, 0.92).dx, p(0, 0.92).dy)
      ..lineTo(p(0.02, 0.4).dx, p(0, 0.4).dy)
      ..close();
    canvas.drawPath(outline, Paint()..color = const Color(0xFF8E3FE0));
    void facet(List<Offset> pts, Color c) =>
        canvas.drawPath(Path()..addPolygon(pts, true), Paint()..color = c);
    facet([
      p(0.25, 0.14),
      p(0.5, 0.14),
      p(0.36, 0.4),
      p(0.02, 0.4),
    ], const Color(0xFFE4B5FF));
    facet([
      p(0.5, 0.14),
      p(0.75, 0.14),
      p(0.98, 0.4),
      p(0.64, 0.4),
    ], const Color(0xFFC77DFF));
    facet([p(0.36, 0.4), p(0.64, 0.4), p(0.5, 0.92)], const Color(0xFFB45CFA));
    facet([p(0.5, 0.14), p(0.64, 0.4), p(0.36, 0.4)], const Color(0xFFF3DBFF));
    facet([p(0.02, 0.4), p(0.36, 0.4), p(0.5, 0.92)], const Color(0xFF9D4EDD));
  }

  @override
  bool shouldRepaint(_GemPainter old) => false;
}

/// Logo mark: a rounded die with the four seat colours as pips.
class LogoMark extends StatelessWidget {
  final double size;
  const LogoMark({super.key, this.size = 72});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFE6DEFF)],
        ),
        border: Border.all(color: Colors.white, width: size * 0.03),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFB9A6FF),
            offset: Offset(0, size * 0.07),
          ),
          BoxShadow(
            color: YC.violet.withValues(alpha: 0.6),
            blurRadius: size * 0.4,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(size * 0.2),
        child: GridView.count(
          crossAxisCount: 2,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: size * 0.1,
          crossAxisSpacing: size * 0.1,
          children: [
            for (final c in YC.seatColors)
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c,
                  boxShadow: [
                    BoxShadow(
                      color: Color.lerp(c, Colors.black, 0.4)!,
                      offset: Offset(0, size * 0.025),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "Yalla Coda" word mark with candy outline.
class Wordmark extends StatelessWidget {
  final double size;
  const Wordmark({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    Text layer(String t, Paint? fg, Color? color) => Text(
      t,
      style: TextStyle(
        fontFamily: YC.fontFamily,
        fontSize: size,
        fontWeight: FontWeight.w700,
        height: 1,
        foreground: fg,
        color: fg == null ? color : null,
        letterSpacing: 0.5,
      ),
    );
    Widget word(String t, List<Color> grad) => Stack(
      children: [
        layer(
          t,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = size * 0.16
            ..strokeJoin = StrokeJoin.round
            ..color = YC.ink,
          null,
        ),
        ShaderMask(
          shaderCallback: (r) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: grad,
          ).createShader(r),
          child: layer(t, null, Colors.white),
        ),
      ],
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        word('Yalla', const [Colors.white, Color(0xFFD9D0FF)]),
        SizedBox(width: size * 0.22),
        word('Coda', const [Color(0xFF7CFFF0), YC.aqua]),
      ],
    );
  }
}

/// Small rounded label like "LV 7".
class Pill extends StatelessWidget {
  final String text;
  final List<Color> colors;
  const Pill(this.text, {super.key, this.colors = YC.playGradient});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(999),
      gradient: LinearGradient(colors: colors),
      border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
    ),
    child: Text(text, style: YC.display(13, color: Colors.white)),
  );
}

/// Slides + fades its child in after [delay] - for staggered entrances.
class EnterAnimation extends StatelessWidget {
  final Widget child;
  final int delayMs;
  final Offset from;

  const EnterAnimation({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.from = const Offset(0, 0.25),
  });

  @override
  Widget build(BuildContext context) {
    final total = 520 + delayMs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      builder: (context, v, child) {
        final local = ((v * total - delayMs) / 520).clamp(0.0, 1.0);
        final e = Curves.easeOutBack.transform(local);
        return Opacity(
          opacity: Curves.easeOut.transform(local),
          child: FractionalTranslation(
            translation: from * (1 - e),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
