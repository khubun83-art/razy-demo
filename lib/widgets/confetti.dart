import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// Coloured pieces thrown up and falling once. Skipped when the phone asks
/// for less motion.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key, this.pieces = 46});

  final int pieces;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _Piece {
  _Piece(math.Random r)
    : angle = -math.pi / 2 + (r.nextDouble() - .5) * 2.2,
      speed = .5 + r.nextDouble() * .9,
      spin = (r.nextDouble() - .5) * 12,
      size = 6 + r.nextDouble() * 6,
      color = _colors[r.nextInt(_colors.length)];

  final double angle, speed, spin, size;
  final Color color;

  static const _colors = [
    AppColors.yellow,
    AppColors.pink,
    AppColors.green,
    AppColors.purple,
    AppColors.orange,
  ];
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  late final List<_Piece> _pieces;

  @override
  void initState() {
    super.initState();
    final random = math.Random();
    _pieces = [for (var i = 0; i < widget.pieces; i++) _Piece(random)];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          size: Size.infinite,
          painter: _ConfettiPainter(_pieces, _controller.value),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.t);

  final List<_Piece> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final origin = Offset(size.width / 2, size.height * .55);
    for (final p in pieces) {
      // Thrown outward, then pulled down.
      final dx = math.cos(p.angle) * p.speed * size.width * .7 * t;
      final dy =
          math.sin(p.angle) * p.speed * size.height * .6 * t +
          size.height * .9 * t * t;
      canvas
        ..save()
        ..translate(origin.dx + dx, origin.dy + dy)
        ..rotate(p.spin * t)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * .5,
          ),
          Paint()..color = p.color.withValues(alpha: (1 - t * t).clamp(0, 1)),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
