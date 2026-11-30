import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../characters/character_view.dart';
import '../characters/crew.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_background.dart';

/// Opening animation (about 3.5 s, tap to skip):
///  1. the Coda Crew drops onto the stage one by one and bounces,
///  2. the logo die spins in over a rotating sunburst,
///  3. the word mark pops, the tagline slides up, a loading bar fills,
///  4. everyone cheers and the app fades in.
class IntroScreen extends StatefulWidget {
  final VoidCallback onDone;
  const IntroScreen({super.key, required this.onDone});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with TickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );
  late final AnimationController _rays = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();
  bool _done = false;

  static final _cast = [
    'fox',
    'robot',
    'cat',
    'lion',
    'frog',
  ].map(Crew.byKey).toList();

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(_finish);
  }

  void _finish() {
    if (_done || !mounted) return;
    _done = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _c.dispose();
    _rays.dispose();
    super.dispose();
  }

  double _iv(double begin, double end, [Curve curve = Curves.linear]) =>
      curve.transform(((_c.value - begin) / (end - begin)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _finish,
        child: GameBackground(
          intense: true,
          child: SafeArea(
            child: AnimatedBuilder(
              animation: Listenable.merge([_c, _rays]),
              builder: (context, _) {
                final logoIn = _iv(0.32, 0.58, Curves.elasticOut);
                final wordIn = _iv(0.46, 0.66, Curves.easeOutBack);
                final tagIn = _iv(0.62, 0.8, Curves.easeOutCubic);
                final barIn = _iv(0.7, 0.98, Curves.easeInOut);
                final cheer = _c.value > 0.8;
                final fadeOut = 1 - _iv(0.93, 1.0);

                return Opacity(
                  opacity: fadeOut,
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final w = min(box.maxWidth, 480.0);
                      final charSize = w / 5.6;
                      return Column(
                        children: [
                          const Spacer(flex: 3),
                          // ---- logo over sunburst
                          SizedBox(
                            height: w * 0.62,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Opacity(
                                  opacity: _iv(0.3, 0.5),
                                  child: Transform.rotate(
                                    angle: _rays.value * 2 * pi,
                                    child: CustomPaint(
                                      size: Size.square(w * 0.95),
                                      painter: _RaysPainter(),
                                    ),
                                  ),
                                ),
                                Transform.rotate(
                                  angle: (1 - logoIn) * -pi,
                                  child: Transform.scale(
                                    scale: logoIn,
                                    child: LogoMark(size: w * 0.3),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Opacity(
                            opacity: wordIn.clamp(0.0, 1.0),
                            child: Transform.scale(
                              scale: 0.5 + 0.5 * wordIn,
                              child: Wordmark(size: w * 0.13),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Opacity(
                            opacity: tagIn,
                            child: Transform.translate(
                              offset: Offset(0, 20 * (1 - tagIn)),
                              child: Text(
                                'ROLL  ·  RACE  ·  WIN',
                                style: YC
                                    .display(16, color: YC.muted)
                                    .copyWith(letterSpacing: 4),
                              ),
                            ),
                          ),
                          const Spacer(flex: 2),
                          // ---- the crew drops in
                          SizedBox(
                            height: charSize * 1.6,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                for (var i = 0; i < _cast.length; i++)
                                  _dropIn(i, charSize, cheer, box.maxHeight),
                              ],
                            ),
                          ),
                          // stage / table edge
                          Container(
                            width: w * 0.92,
                            height: 10,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              gradient: LinearGradient(
                                colors: [
                                  YC.violet.withValues(alpha: 0),
                                  YC.violet.withValues(alpha: 0.7),
                                  YC.violet.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(flex: 2),
                          // ---- loading bar
                          Opacity(
                            opacity: _iv(0.66, 0.74),
                            child: Container(
                              width: w * 0.5,
                              height: 10,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(99),
                                color: Colors.black.withValues(alpha: 0.35),
                                border: Border.all(color: YC.glassBorder),
                              ),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: max(0.04, barIn),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(99),
                                      gradient: const LinearGradient(
                                        colors: YC.playGradient,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Opacity(
                            opacity: _iv(0.7, 0.78) * 0.7,
                            child: Text(
                              'Tap to skip',
                              style: YC.display(
                                12,
                                color: YC.muted,
                                weight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _dropIn(int i, double size, bool cheer, double screenH) {
    final start = 0.04 + i * 0.07;
    final t = _iv(start, start + 0.22, Curves.bounceOut);
    final visible = _c.value >= start;
    // middle character is biggest
    final scale = i == 2 ? 1.35 : (i == 1 || i == 3 ? 1.1 : 0.92);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size * 0.02),
      child: Opacity(
        opacity: visible ? 1 : 0,
        child: Transform.translate(
          offset: Offset(0, -(1 - t) * screenH * 0.7),
          child: CharacterView(
            member: _cast[i],
            size: size * scale,
            mood: cheer ? Mood.happy : Mood.idle,
          ),
        ),
      ),
    );
  }
}

class _RaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            YC.sunny.withValues(alpha: 0.35),
            YC.violet.withValues(alpha: 0.12),
            YC.violet.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    final ray = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.22),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    for (var i = 0; i < 12; i++) {
      final a = i * pi / 6;
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + cos(a - 0.11) * r, c.dy + sin(a - 0.11) * r)
        ..lineTo(c.dx + cos(a + 0.11) * r, c.dy + sin(a + 0.11) * r)
        ..close();
      canvas.drawPath(path, ray);
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => false;
}
