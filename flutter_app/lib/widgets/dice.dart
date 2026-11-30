import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A chunky 3D die. Tumbles while [rolling], lands with a bounce, and
/// pulses with the current player's colour when it can be tapped.
class DiceView extends StatefulWidget {
  final int? value;
  final bool rolling;
  final bool enabled;
  final Color color;
  final VoidCallback? onTap;
  final double size;

  const DiceView({
    super.key,
    required this.value,
    required this.rolling,
    required this.enabled,
    required this.color,
    this.onTap,
    this.size = 84,
  });

  @override
  State<DiceView> createState() => _DiceViewState();
}

class _DiceViewState extends State<DiceView> with TickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final AnimationController _land = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: 1,
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    _sync(null);
  }

  @override
  void didUpdateWidget(DiceView old) {
    super.didUpdateWidget(old);
    _sync(old);
  }

  void _sync(DiceView? old) {
    if (widget.rolling && !_spin.isAnimating) _spin.repeat();
    if (!widget.rolling && _spin.isAnimating) {
      _spin.stop();
      _spin.value = 0;
      _land.forward(from: 0);
    }
    if (widget.enabled && !_pulse.isAnimating) _pulse.repeat(reverse: true);
    if (!widget.enabled && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    _land.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return GestureDetector(
      onTap: widget.enabled ? widget.onTap : null,
      child: AnimatedBuilder(
        animation: Listenable.merge([_spin, _land, _pulse]),
        builder: (context, _) {
          final spin = _spin.value;
          final land = Curves.elasticOut.transform(_land.value);
          final hop = widget.rolling ? -sin(spin * pi) * s * 0.22 : 0.0;
          final scale = widget.rolling ? 0.92 : 0.85 + 0.15 * land;
          final angle = widget.rolling
              ? spin * 2 * pi
              : (1 - _land.value) * 0.4;
          final glow = widget.enabled ? 0.4 + _pulse.value * 0.5 : 0.0;
          return SizedBox(
            width: s * 1.5,
            height: s * 1.5,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // glow ring
                if (widget.enabled)
                  Container(
                    width: s * (1.18 + _pulse.value * 0.12),
                    height: s * (1.18 + _pulse.value * 0.12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(s * 0.36),
                      border: Border.all(
                        color: widget.color.withValues(alpha: glow),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: widget.color.withValues(alpha: glow * 0.6),
                          blurRadius: 24,
                        ),
                      ],
                    ),
                  ),
                // floor shadow
                Positioned(
                  bottom: s * 0.1,
                  child: Container(
                    width: s * (0.8 + hop / s * 0.6),
                    height: s * 0.12,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      color: Colors.black.withValues(alpha: 0.3),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, hop),
                  child: Transform.rotate(
                    angle: angle,
                    child: Transform.scale(scale: scale, child: _cube(s)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _cube(double s) {
    return SizedBox(
      width: s,
      height: s * 1.08,
      child: Stack(
        children: [
          Positioned(
            top: s * 0.08,
            child: Container(
              width: s,
              height: s,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(s * 0.26),
                color: const Color(0xFFA796E6),
              ),
            ),
          ),
          Container(
            width: s,
            height: s,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(s * 0.26),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Color(0xFFECE6FF)],
              ),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: widget.value == null
                ? Center(
                    child: Icon(
                      Icons.touch_app_rounded,
                      size: s * 0.46,
                      color: widget.enabled
                          ? widget.color
                          : const Color(0xFFB4AACF),
                    ),
                  )
                : CustomPaint(painter: _PipPainter(widget.value!)),
          ),
        ],
      ),
    );
  }
}

class _PipPainter extends CustomPainter {
  final int value;
  _PipPainter(this.value);

  static const _layouts = {
    1: [(1, 1)],
    2: [(0, 0), (2, 2)],
    3: [(0, 0), (1, 1), (2, 2)],
    4: [(0, 0), (2, 0), (0, 2), (2, 2)],
    5: [(0, 0), (2, 0), (1, 1), (0, 2), (2, 2)],
    6: [(0, 0), (2, 0), (0, 1), (2, 1), (0, 2), (2, 2)],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width * 0.27;
    final o = size.width * 0.23;
    final r = size.width * (value == 1 ? 0.15 : 0.09);
    for (final (x, y) in _layouts[value]!) {
      final c = Offset(o + step * x, o + step * y);
      final colors = value == 1
          ? const [Color(0xFFFF8BA0), Color(0xFFE0284F)]
          : const [Color(0xFF4A3F86), Color(0xFF1C1640)];
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.4, -0.4),
            colors: colors,
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }
  }

  @override
  bool shouldRepaint(_PipPainter old) => old.value != value;
}
