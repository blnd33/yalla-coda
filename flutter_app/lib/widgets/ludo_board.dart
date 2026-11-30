import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../characters/character_view.dart';
import '../characters/crew.dart';
import '../game/board_geometry.dart';
import '../game/ludo_game.dart';
import '../theme.dart';
import 'effects.dart';

/// A capture "poof" to show at a board point (cell units).
class BoardBurst {
  final int id;
  final Offset point;
  final Color color;
  const BoardBurst(this.id, this.point, this.color);
}

/// Board + character pawns. Pawns hop from square to square.
class LudoBoard extends StatelessWidget {
  final LudoGame game;

  /// Character of each player (index = player).
  final List<CrewMember> members;

  /// Per-token progress overrides used while animating a move.
  final Map<(int, int), int> displayOverride;

  /// Tokens of the human player that can be tapped right now.
  final Set<int> highlighted;
  final void Function(int token)? onTokenTap;
  final List<BoardBurst> bursts;

  const LudoBoard({
    super.key,
    required this.game,
    required this.members,
    this.displayOverride = const {},
    this.highlighted = const {},
    this.onTokenTap,
    this.bursts = const [],
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6E4BFF), Color(0xFF3B2390), Color(0xFF2A1868)],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.35),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 30,
              offset: const Offset(0, 16),
            ),
            BoxShadow(color: YC.violet.withValues(alpha: 0.35), blurRadius: 40),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LayoutBuilder(
            builder: (context, c) {
              final cell = c.maxWidth / BoardGeometry.size;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(painter: _BoardPainter(game.seats)),
                    ),
                  ),
                  ..._tokens(cell),
                  for (final b in bursts)
                    Positioned(
                      key: ValueKey('burst-${b.id}'),
                      left: b.point.dx * cell - cell * 1.6,
                      top: b.point.dy * cell - cell * 1.6,
                      child: Burst(color: b.color, size: cell * 3.2),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _tokens(double cell) {
    // Group tokens by where they are drawn so stacked tokens fan out.
    final groups = <String, List<(int, int, Offset)>>{};
    for (var p = 0; p < game.playerCount; p++) {
      for (var t = 0; t < game.tokensPerPlayer; t++) {
        final prog = displayOverride[(p, t)] ?? game.progress[p][t];
        final pt = BoardGeometry.tokenPoint(game, p, t, prog);
        final key = '${pt.dx.toStringAsFixed(2)}:${pt.dy.toStringAsFixed(2)}';
        (groups[key] ??= []).add((p, t, pt));
      }
    }

    final normal = <Widget>[];
    final onTop = <Widget>[];
    for (final group in groups.values) {
      final n = group.length;
      for (var i = 0; i < n; i++) {
        final (p, t, pt) = group[i];
        final scale = n == 1 ? 1.0 : (n == 2 ? 0.78 : 0.64);
        final angle = 2 * pi * i / n - pi / 2;
        final spread = n == 1 ? 0.0 : 0.24;
        final center = Offset(
          (pt.dx + cos(angle) * spread) * cell,
          (pt.dy + sin(angle) * spread) * cell,
        );
        final hot = p == 0 && highlighted.contains(t);
        final w = _Pawn(
          key: ValueKey('tok-$p-$t'),
          center: center,
          size: cell * 1.25 * scale,
          member: members[p],
          color: YC.seatColors[game.seats[p]],
          hot: hot,
          active: game.current == p && !game.isOver,
          onTap: hot ? () => onTokenTap?.call(t) : null,
        );
        (hot ? onTop : normal).add(w);
      }
    }
    // Lower pawns drawn later so they overlap correctly; tappable on top.
    normal.sort(
      (a, b) => (a as _Pawn).center.dy.compareTo((b as _Pawn).center.dy),
    );
    return [...normal, ...onTop];
  }
}

/// A character pawn standing on a little base. Hops when its square changes.
class _Pawn extends StatefulWidget {
  final Offset center;
  final double size;
  final CrewMember member;
  final Color color;
  final bool hot;
  final bool active;
  final VoidCallback? onTap;

  const _Pawn({
    super.key,
    required this.center,
    required this.size,
    required this.member,
    required this.color,
    required this.hot,
    required this.active,
    this.onTap,
  });

  @override
  State<_Pawn> createState() => _PawnState();
}

class _PawnState extends State<_Pawn> with TickerProviderStateMixin {
  late Offset _from = widget.center;
  late Offset _to = widget.center;
  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 170),
    value: 1,
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void initState() {
    super.initState();
    if (widget.hot) _pulse.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_Pawn old) {
    super.didUpdateWidget(old);
    if (widget.center != _to) {
      _from = Offset.lerp(_from, _to, _hop.value)!;
      _to = widget.center;
      final far = (_to - _from).distance > widget.size * 2.5;
      _hop.duration = Duration(milliseconds: far ? 380 : 170);
      _hop.forward(from: 0);
    }
    if (widget.hot && !_pulse.isAnimating) _pulse.repeat(reverse: true);
    if (!widget.hot && _pulse.isAnimating) {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _hop.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return AnimatedBuilder(
      animation: Listenable.merge([_hop, _pulse]),
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_hop.value);
        final pos = Offset.lerp(_from, _to, t)!;
        final lift = sin(_hop.value * pi) * s * 0.55;
        return Positioned(
          left: pos.dx - s / 2,
          top: pos.dy - s * 0.62,
          width: s,
          height: s,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // halo for tappable pawns
                if (widget.hot)
                  Positioned(
                    bottom: -s * 0.02,
                    child: Container(
                      width: s * (0.95 + _pulse.value * 0.35),
                      height: s * (0.42 + _pulse.value * 0.14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: YC.ink.withValues(
                            alpha: 0.85 - _pulse.value * 0.4,
                          ),
                          width: 2.5,
                        ),
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                // base disc
                Positioned(
                  bottom: s * 0.04,
                  child: Container(
                    width: s * 0.74,
                    height: s * 0.26,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: Colors.white,
                      border: Border.all(
                        color: widget.color,
                        width: max(1.5, s * 0.05),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 3,
                          offset: const Offset(0, 1.5),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom:
                      s * 0.1 +
                      lift +
                      (widget.hot ? _pulse.value * s * 0.12 : 0),
                  child: child!,
                ),
              ],
            ),
          ),
        );
      },
      child: CharacterView(
        member: widget.member,
        tint: widget.color,
        size: s * 0.92,
        shadow: false,
        animate: widget.hot || widget.active,
        mood: widget.hot ? Mood.happy : Mood.idle,
      ),
    );
  }
}

/// Paints the static board in the base frame, then rotates it so seat 0
/// ends up bottom-left (see BoardGeometry).
class _BoardPainter extends CustomPainter {
  final List<int> activeSeats;
  _BoardPainter(this.activeSeats);

  static const _paper = Color(0xFFFFF8EE);
  static const _tileLine = Color(0xFFE7DCF5);

  @override
  void paint(Canvas canvas, Size size) {
    final cs = size.width / BoardGeometry.size;
    canvas.save();
    canvas.translate(0, size.height);
    canvas.rotate(-pi / 2);

    Color seat(int s) => activeSeats.contains(s)
        ? YC.seatColors[s]
        : Color.lerp(YC.seatColors[s], _paper, 0.62)!;
    Color dark(Color c) => Color.lerp(c, Colors.black, 0.22)!;
    Rect cellRect(int r, int c) => Rect.fromLTWH(c * cs, r * cs, cs, cs);

    final fill = Paint()..isAntiAlias = true;
    canvas.drawRect(Offset.zero & size, fill..color = _paper);

    // ---- yards ("houses") ------------------------------------------------
    for (var s = 0; s < 4; s++) {
      final (r0, c0) = BoardGeometry.yardOrigin(s);
      final rect = Rect.fromLTWH(
        c0 * cs,
        r0 * cs,
        6 * cs,
        6 * cs,
      ).deflate(cs * 0.12);
      final house = RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.9));
      fill.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color.lerp(seat(s), Colors.white, 0.18)!, dark(seat(s))],
      ).createShader(rect);
      canvas.drawRRect(house, fill);
      fill.shader = null;
      // polka dots
      for (var i = 0; i < 6; i++) {
        for (var j = 0; j < 6; j++) {
          if ((i + j).isOdd) continue;
          canvas.drawCircle(
            Offset(
              rect.left + (i + 0.5) * rect.width / 6,
              rect.top + (j + 0.5) * rect.height / 6,
            ),
            cs * 0.09,
            fill..color = Colors.white.withValues(alpha: 0.16),
          );
        }
      }
      final inner = RRect.fromRectAndRadius(
        rect.deflate(cs * 0.78),
        Radius.circular(cs * 0.7),
      );
      canvas.drawRRect(
        inner.shift(Offset(0, cs * 0.1)),
        fill..color = dark(seat(s)).withValues(alpha: 0.6),
      );
      canvas.drawRRect(inner, fill..color = Colors.white);
      for (final (dx, dy) in const [
        (2.0, 2.0),
        (4.0, 2.0),
        (2.0, 4.0),
        (4.0, 4.0),
      ]) {
        final c = Offset((c0 + dx) * cs, (r0 + dy) * cs);
        canvas.drawCircle(
          c,
          cs * 0.56,
          fill..color = seat(s).withValues(alpha: 0.2),
        );
        canvas.drawCircle(
          c,
          cs * 0.56,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = cs * 0.06
            ..color = seat(s).withValues(alpha: 0.55),
        );
      }
    }

    // ---- track tiles ------------------------------------------------------
    final tileStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1, cs * 0.035)
      ..color = _tileLine;
    for (var i = 0; i < BoardGeometry.track.length; i++) {
      final (r, c) = BoardGeometry.track[i];
      final tile = RRect.fromRectAndRadius(
        cellRect(r, c).deflate(cs * 0.06),
        Radius.circular(cs * 0.22),
      );
      final startSeat = i % 13 == 0 ? i ~/ 13 : null;
      if (startSeat != null) {
        canvas.drawRRect(tile, fill..color = seat(startSeat));
        final (nr, nc) = BoardGeometry.track[(i + 1) % 52];
        _chevron(
          canvas,
          tile.center,
          Offset((nc - c).toDouble(), (nr - r).toDouble()),
          cs,
          Colors.white,
        );
      } else if (LudoGame.safeCells.contains(i)) {
        canvas.drawRRect(tile, fill..color = const Color(0xFFFFF0BF));
        _star(
          canvas,
          tile.center,
          cs * 0.34,
          fill..color = const Color(0xFFFFB627),
        );
      } else {
        canvas.drawRRect(tile, fill..color = Colors.white);
        canvas.drawRRect(tile, tileStroke);
      }
    }

    // ---- home columns -------------------------------------------------------
    for (var s = 0; s < 4; s++) {
      for (var i = 0; i < 5; i++) {
        final (r, c) = BoardGeometry.homeColumnCell(s, i);
        final rect = cellRect(r, c).deflate(cs * 0.06);
        final tile = RRect.fromRectAndRadius(rect, Radius.circular(cs * 0.22));
        fill.shader = LinearGradient(
          colors: [Color.lerp(seat(s), Colors.white, 0.25)!, seat(s)],
        ).createShader(rect);
        canvas.drawRRect(tile, fill);
        fill.shader = null;
        final (nr, nc) = i < 4
            ? BoardGeometry.homeColumnCell(s, i + 1)
            : (7, 7);
        _chevron(
          canvas,
          rect.center,
          Offset((nc - c).sign.toDouble(), (nr - r).sign.toDouble()),
          cs,
          Colors.white.withValues(alpha: 0.75),
        );
      }
    }

    // ---- centre -----------------------------------------------------------------
    final c0 = Offset(6 * cs, 6 * cs), c1 = Offset(9 * cs, 6 * cs);
    final c2 = Offset(9 * cs, 9 * cs), c3 = Offset(6 * cs, 9 * cs);
    final mid = Offset(7.5 * cs, 7.5 * cs);
    final tris = [
      [c0, c3, mid],
      [c0, c1, mid],
      [c1, c2, mid],
      [c3, c2, mid],
    ];
    for (var s = 0; s < 4; s++) {
      final path = Path()..addPolygon(tris[s], true);
      fill.shader =
          RadialGradient(
            center: Alignment.center,
            radius: 0.7,
            colors: [dark(seat(s)), seat(s)],
          ).createShader(
            Rect.fromCenter(center: mid, width: 3 * cs, height: 3 * cs),
          );
      canvas.drawPath(path, fill);
      fill.shader = null;
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = cs * 0.08
          ..color = Colors.white,
      );
    }
    canvas.drawCircle(mid, cs * 0.62, fill..color = Colors.white);
    canvas.drawCircle(mid, cs * 0.5, fill..color = const Color(0xFFFFE9A8));
    _star(canvas, mid, cs * 0.4, fill..color = const Color(0xFFFFB627));

    canvas.restore();
  }

  void _chevron(Canvas canvas, Offset c, Offset dir, double cs, Color color) {
    final d = dir.distance == 0 ? const Offset(1, 0) : dir / dir.distance;
    final n = Offset(-d.dy, d.dx);
    final tip = c + d * cs * 0.18;
    final path = Path()
      ..moveTo(
        (tip - d * cs * 0.22 + n * cs * 0.2).dx,
        (tip - d * cs * 0.22 + n * cs * 0.2).dy,
      )
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(
        (tip - d * cs * 0.22 - n * cs * 0.2).dx,
        (tip - d * cs * 0.22 - n * cs * 0.2).dy,
      );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = cs * 0.09
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  void _star(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final rad = i.isEven ? r : r * 0.46;
      final a = -pi / 2 + i * pi / 5;
      final p = c + Offset(cos(a) * rad, sin(a) * rad);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path..close(), paint);
  }

  @override
  bool shouldRepaint(_BoardPainter old) => old.activeSeats != activeSeats;
}
