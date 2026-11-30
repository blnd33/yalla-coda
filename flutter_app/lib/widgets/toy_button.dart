import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// A chunky, glossy 3D button that physically presses down - like a
/// board-game piece. Optional shimmer sweep for the main call to action.
class ToyButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final List<Color> colors;
  final double height;
  final double depth;
  final double radius;
  final bool shimmer;
  final bool expand;

  const ToyButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.colors = YC.aquaGradient,
    this.height = 58,
    this.depth = 6,
    this.radius = 20,
    this.shimmer = false,
    this.expand = true,
  });

  @override
  State<ToyButton> createState() => _ToyButtonState();
}

class _ToyButtonState extends State<ToyButton>
    with SingleTickerProviderStateMixin {
  bool _down = false;
  AnimationController? _shine;

  @override
  void initState() {
    super.initState();
    _syncShine();
  }

  @override
  void didUpdateWidget(ToyButton old) {
    super.didUpdateWidget(old);
    _syncShine();
  }

  void _syncShine() {
    if (widget.shimmer && widget.onPressed != null) {
      _shine ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2600),
      )..repeat();
    } else {
      _shine?.dispose();
      _shine = null;
    }
  }

  @override
  void dispose() {
    _shine?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final colors = enabled
        ? widget.colors
        : const [Color(0xFF4A4470), Color(0xFF39335C)];
    final edge = Color.lerp(colors.last, Colors.black, 0.35)!;
    final press = _down ? widget.depth - 1 : 0.0;

    Widget face = Container(
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.radius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.25),
          width: 1.5,
        ),
      ),
      child: Stack(
        children: [
          // gloss
          Positioned(
            left: 10,
            right: 10,
            top: 4,
            height: widget.height * 0.38,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.radius),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.35),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          if (_shine != null)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.radius),
                child: AnimatedBuilder(
                  animation: _shine!,
                  builder: (context, _) {
                    final v = Curves.easeInOut.transform(
                      min(1, _shine!.value * 1.6),
                    );
                    return FractionalTranslation(
                      translation: Offset(-1.2 + v * 2.6, 0),
                      child: Transform.rotate(
                        angle: 0.35,
                        child: Container(
                          width: 40,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0),
                                Colors.white.withValues(alpha: 0.45),
                                Colors.white.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          Center(
            child: DefaultTextStyle(
              style: YC
                  .display(20, color: enabled ? Colors.white : YC.muted)
                  .copyWith(
                    shadows: [
                      Shadow(
                        color: edge.withValues(alpha: 0.8),
                        offset: const Offset(0, 2),
                        blurRadius: 0,
                      ),
                    ],
                  ),
              child: IconTheme(
                data: IconThemeData(
                  color: enabled ? Colors.white : YC.muted,
                  size: 26,
                ),
                child: widget.child,
              ),
            ),
          ),
        ],
      ),
    );

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapUp: enabled ? (_) => setState(() => _down = false) : null,
      onTapCancel: enabled ? () => setState(() => _down = false) : null,
      onTap: widget.onPressed,
      child: SizedBox(
        width: widget.expand ? double.infinity : null,
        height: widget.height + widget.depth,
        child: Stack(
          children: [
            // the "side" of the button
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: widget.height,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: edge,
                  borderRadius: BorderRadius.circular(widget.radius),
                  boxShadow: enabled
                      ? [
                          BoxShadow(
                            color: colors.first.withValues(alpha: 0.35),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : null,
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 70),
              left: 0,
              right: 0,
              top: press,
              child: face,
            ),
          ],
        ),
      ),
    );
  }
}
