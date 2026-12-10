import 'package:flutter/material.dart';

/// The warm colours of the home screen.
abstract final class HomeColors {
  static const coral = Color(0xFFF4662F);
  static const rose = Color(0xFFE23E57);
  static const teal = Color(0xFF0E9F86);
  static const sun = Color(0xFFFFC53D);
  static const ink = Color(0xFF263238);

  static Color paper(Brightness brightness) => brightness == Brightness.dark
      ? const Color(0xFF171A1C)
      : const Color(0xFFFFF6E5);
}

/// A flat sky with a sun (or moon) and two rolling hills.
class SunnyScenePainter extends CustomPainter {
  const SunnyScenePainter({required this.night});

  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Paint fill(int day, int dark) => Paint()..color = Color(night ? dark : day);

    canvas.drawRect(Offset.zero & size, fill(0xFF7FD3F2, 0xFF17384A));
    // Sun and clouds stay in the strip of sky above razybot and the bubble.
    canvas.drawCircle(Offset(w * .88, 25), 18, fill(0xFFFFD54F, 0xFFE8E4C9));

    // Two puffy clouds.
    final cloud = fill(0xFFFFFFFF, 0xFF2C5266);
    for (final c in [Offset(w * .1, 24), Offset(w * .55, 20)]) {
      canvas.drawCircle(c, 10, cloud);
      canvas.drawCircle(c.translate(13, -5), 13, cloud);
      canvas.drawCircle(c.translate(28, 0), 9, cloud);
      canvas.drawRRect(
        RRect.fromLTRBR(
          c.dx - 9,
          c.dy,
          c.dx + 36,
          c.dy + 10,
          const Radius.circular(5),
        ),
        cloud,
      );
    }

    canvas.drawPath(
      Path()
        ..moveTo(0, h * .6)
        ..quadraticBezierTo(w * .25, h * .46, w * .55, h * .62)
        ..quadraticBezierTo(w * .8, h * .74, w, h * .56)
        ..lineTo(w, h)
        ..lineTo(0, h),
      fill(0xFF7BCB6B, 0xFF234C3A),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .74)
        ..quadraticBezierTo(w * .35, h * .64, w * .65, h * .76)
        ..quadraticBezierTo(w * .85, h * .84, w, h * .72)
        ..lineTo(w, h)
        ..lineTo(0, h),
      fill(0xFF4FAF59, 0xFF1B3B2E),
    );
  }

  @override
  bool shouldRepaint(SunnyScenePainter old) => old.night != night;
}
