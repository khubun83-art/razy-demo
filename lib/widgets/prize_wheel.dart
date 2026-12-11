import 'dart:math';

import 'package:flutter/material.dart';

/// Spins and stops with [winner] under the pointer at the top.
class PrizeWheel extends StatelessWidget {
  const PrizeWheel({
    super.key,
    required this.names,
    required this.weights,
    required this.winner,
    this.onStopped,
  });

  final List<String> names;

  /// The size of each part, in percent.
  final List<int> weights;

  /// Null until the player has spun.
  final int? winner;
  final VoidCallback? onStopped;

  @override
  Widget build(BuildContext context) {
    final picked = winner;
    var end = 0.0;
    if (picked != null) {
      final before = weights.take(picked).fold(0, (a, b) => a + b);
      // Five full turns, then to the middle of the winning part.
      end = 5 * 2 * pi - (before + weights[picked] / 2) * 2 * pi / 100;
    }
    return Column(
      children: [
        const Icon(Icons.arrow_drop_down_rounded, size: 40),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: end),
          duration: MediaQuery.of(context).disableAnimations
              ? Duration.zero
              : const Duration(seconds: 5),
          curve: Curves.easeOutQuart,
          onEnd: onStopped,
          builder: (context, angle, child) =>
              Transform.rotate(angle: angle, child: child),
          child: CustomPaint(
            size: const Size.square(260),
            painter: _Wheel(names, weights),
          ),
        ),
      ],
    );
  }
}

class _Wheel extends CustomPainter {
  _Wheel(this.names, this.weights);

  final List<String> names;
  final List<int> weights;

  static const _colors = [
    Color(0xFF9A3412),
    Color(0xFF166534),
    Color(0xFF854D0E),
    Color(0xFF0F766E),
    Color(0xFF9F1239),
    Color(0xFF44403C),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero), radius = size.width / 2;
    if (names.isEmpty) return;
    // The first part starts at the top and goes clockwise.
    var start = -pi / 2;
    for (var i = 0; i < names.length; i++) {
      final slice = weights[i] * 2 * pi / 100;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        slice,
        true,
        Paint()..color = _colors[i % _colors.length],
      );
      final from = start;
      start += slice;
      // A thin part has no room for its name; the list below has it.
      if (weights[i] < 7) continue;
      final text = TextPainter(
        text: TextSpan(
          text: names[i],
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: radius * 0.65);
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(from + slice / 2);
      text.paint(canvas, Offset(radius * 0.28, -text.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Wheel old) =>
      old.names.join() != names.join() || old.weights.join() != weights.join();
}
