import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'character_painter.dart';
import 'crew.dart';

export 'character_painter.dart' show Mood;

/// An animated Coda Crew character: idle bob with squash & stretch,
/// random blinks and glances. [Mood.happy] makes it jump for joy.
class CharacterView extends StatefulWidget {
  final CrewMember member;
  final double size;

  /// Paint the body in this colour instead of the character's own
  /// (used for board tokens, which take their seat colour).
  final Color? tint;
  final Mood mood;
  final bool animate;
  final bool shadow;

  const CharacterView({
    super.key,
    required this.member,
    this.size = 96,
    this.tint,
    this.mood = Mood.idle,
    this.animate = true,
    this.shadow = true,
  });

  @override
  State<CharacterView> createState() => _CharacterViewState();
}

class _CharacterViewState extends State<CharacterView>
    with TickerProviderStateMixin {
  static final _rng = Random();

  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 1900 + _rng.nextInt(600)),
  );
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 170),
  );
  Timer? _blinkTimer;
  double _look = 0;

  @override
  void initState() {
    super.initState();
    _idle.value = _rng.nextDouble();
    _sync();
  }

  @override
  void didUpdateWidget(CharacterView old) {
    super.didUpdateWidget(old);
    if (old.animate != widget.animate || old.mood != widget.mood) _sync();
  }

  void _sync() {
    if (widget.animate) {
      _idle.duration = widget.mood == Mood.happy
          ? const Duration(milliseconds: 620)
          : Duration(milliseconds: 1900 + _rng.nextInt(600));
      _idle.repeat();
      _scheduleBlink();
    } else {
      _idle.stop();
      _blinkTimer?.cancel();
    }
  }

  void _scheduleBlink() {
    _blinkTimer?.cancel();
    _blinkTimer = Timer(
      Duration(milliseconds: 1800 + _rng.nextInt(2600)),
      () async {
        if (!mounted) return;
        if (_rng.nextDouble() < 0.35) {
          setState(() => _look = (_rng.nextDouble() * 2 - 1) * 0.9);
        }
        await _blink.forward();
        if (!mounted) return;
        await _blink.reverse();
        if (mounted && widget.animate) _scheduleBlink();
      },
    );
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _idle.dispose();
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: Listenable.merge([_idle, _blink]),
          builder: (context, _) {
            final t = _idle.value;
            double lift, squash;
            if (widget.mood == Mood.happy) {
              // Jump for joy: up, land with a squash.
              final j = sin(t * pi);
              lift = j;
              squash = 1 + (t < 0.12 || t > 0.88 ? 0.12 : -0.05);
            } else if (widget.mood == Mood.sad) {
              lift = 0;
              squash = 1.03 + sin(t * 2 * pi) * 0.015;
            } else {
              final w = sin(t * 2 * pi);
              lift = max(0, w) * 0.22;
              squash = 1 + (w < 0 ? -w * 0.05 : -w * 0.03);
            }
            return CustomPaint(
              painter: CharacterPainter(
                species: widget.member.species,
                color: widget.tint ?? widget.member.color,
                eyeOpen: 1 - _blink.value,
                lift: widget.animate ? lift : 0,
                squash: widget.animate ? squash : 1,
                look: _look,
                mood: widget.mood,
                shadow: widget.shadow,
                simple: widget.size < 40,
              ),
            );
          },
        ),
      ),
    );
  }
}
