import 'dart:math';

import 'package:flutter/material.dart';

/// Spins and stops with [winner] under the pointer at the top.
class PrizeWheel extends StatelessWidget {
  const PrizeWheel({super.key, required this.names, required this.winner});

  final List<String> names;

  /// Null until someone is picked.
  final int? winner;

  @override
  Widget build(BuildContext context) {
    final picked = winner;
    // Five full turns, then to the middle of the winner's slice.
    final end = picked == null
        ? 0.0
        : 5 * 2 * pi - (picked + 0.5) * 2 * pi / names.length;
    return Column(
      children: [
        const Icon(Icons.arrow_drop_down_rounded, size: 40),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: end),
          duration: const Duration(seconds: 5),
          curve: Curves.easeOutQuart,
          builder: (context, angle, child) =>
              Transform.rotate(angle: angle, child: child),
          child: CustomPaint(
            size: const Size.square(260),
            painter: _Wheel(names),
          ),
        ),
      ],
    );
  }
}

class _Wheel extends CustomPainter {
  _Wheel(this.names);

  final List<String> names;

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
    final slice = 2 * pi / names.length;
    for (var i = 0; i < names.length; i++) {
      // Slice 0 starts at the top and goes clockwise.
      final start = -pi / 2 + i * slice;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        slice,
        true,
        Paint()..color = _colors[i % _colors.length],
      );
      // Too many names would only be a smudge.
      if (names.length > 24) continue;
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
        ..rotate(start + slice / 2);
      text.paint(canvas, Offset(radius * 0.28, -text.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Wheel old) => old.names.join() != names.join();
}
