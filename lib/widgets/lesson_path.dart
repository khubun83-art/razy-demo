import 'package:flutter/material.dart';

import '../data/courses.dart';
import '../pages/guide_page.dart';
import '../pages/lesson_page.dart';
import '../state/progress.dart';
import '../theme.dart';
import 'smooth_page_route.dart';

/// A trail over the mountains. Every lesson has two stops: read its document,
/// then practise.
class LessonPath extends StatelessWidget {
  const LessonPath({super.key, required this.course});

  final Course course;

  static const _offsets = [0.0, 0.5, 0.75, 0.3, -0.3, -0.75, -0.5];

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final next = progress.nextLessonIndex(course);
    final stops = <_Stop>[];
    for (var i = 0; i < course.lessons.length; i++) {
      final lesson = course.lessons[i];
      final unlocked = progress.isUnlocked(course, i);
      final done = progress.isCompleted(course.id, lesson.id);
      final read =
          done ||
          progress.hasRead(lesson.id) ||
          i < progress.startAt(course.id);
      stops.add(
        _Stop(
          key: ValueKey('lesson-${lesson.id}'),
          icon: Icons.menu_book_rounded,
          title: lesson.title,
          subtitle: 'อ่านก่อน',
          done: done || progress.hasRead(lesson.id),
          unlocked: unlocked,
          current: i == next && !read,
          locked: 'เรียนบทก่อนหน้าให้จบเพื่อปลดล็อก',
          page: () => GuidePage(course: course, lesson: lesson),
        ),
      );
      stops.add(
        _Stop(
          key: ValueKey('practice-${lesson.id}'),
          icon: lesson.icon,
          title: 'ฝึก: ${lesson.subtitle}',
          subtitle: 'ทำแบบฝึก',
          done: done,
          unlocked: unlocked && read,
          current: i == next && read,
          locked: 'อ่านเอกสารของบทนี้ก่อน',
          page: () => LessonPage(course: course, lesson: lesson),
        ),
      );
    }

    double offset(int i) => _offsets[i % _offsets.length];
    return CustomPaint(
      painter: _MountainPainter(
        context.colors.mountain,
        context.colors.background,
      ),
      child: Column(
        children: [
          for (var i = 0; i < stops.length; i++) ...[
            if (i > 0)
              _Connector(
                from: offset(i - 1),
                to: offset(i),
                done: stops[i - 1].done,
              ),
            Align(
              alignment: Alignment(offset(i), 0),
              child: _Node(stop: stops[i], color: course.color),
            ),
          ],
          const SizedBox(height: 18),
          Image.asset(AppColors.logo, height: 84),
          const Icon(Icons.flag_rounded, color: AppColors.pink, size: 32),
          Text(
            'ยอดเขา ${course.name}',
            style: TextStyle(color: context.colors.muted),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _Stop {
  const _Stop({
    required this.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.done,
    required this.unlocked,
    required this.current,
    required this.locked,
    required this.page,
  });

  final Key key;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool done;
  final bool unlocked;
  final bool current;

  /// Message shown when tapped while locked.
  final String locked;
  final Widget Function() page;
}

class _Node extends StatelessWidget {
  const _Node({required this.stop, required this.color});

  final _Stop stop;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fill = stop.done
        ? AppColors.green
        : stop.unlocked
        ? color
        : colors.surfaceHigh;
    return InkWell(
      key: stop.key,
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        if (!stop.unlocked) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(stop.locked)));
          return;
        }
        Navigator.of(context).push(SmoothPageRoute(stop.page()));
      },
      child: SizedBox(
        width: 170,
        child: Column(
          children: [
            // The razybot logo marks where the learner is.
            if (stop.current) Image.asset(AppColors.logo, height: 54),
            Container(
              width: 70,
              height: 66,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(26),
                border: stop.current
                    ? Border.all(color: Colors.white, width: 3)
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darken(fill),
                    offset: const Offset(0, 6),
                  ),
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 18,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Icon(
                stop.done
                    ? Icons.check_rounded
                    : stop.unlocked
                    ? stop.icon
                    : Icons.lock_rounded,
                color: stop.done || stop.unlocked ? Colors.white : colors.muted,
                size: 32,
              ),
            ),
            const SizedBox(height: 13),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: cardDecoration(
                context,
                border: stop.current ? color : null,
              ),
              child: Column(
                children: [
                  Text(
                    stop.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    stop.subtitle,
                    style: TextStyle(color: colors.muted, fontSize: 11),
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

/// Isometric block mountains repeated down both sides of the trail.
class _MountainPainter extends CustomPainter {
  const _MountainPainter(this.color, this.background);

  final Color color;
  final Color background;

  /// Cells across one mountain, and the height of its summit.
  static const _cells = 9;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    var left = true;
    var variant = 0;
    for (var y = 40.0; y < size.height - 120; y += 290) {
      _mountain(canvas, Offset(left ? w * .16 : w * .84, y), w * .075, variant);
      left = !left;
      variant++;
    }
  }

  /// [origin] is the far corner of the ground square.
  void _mountain(Canvas canvas, Offset origin, double tile, int variant) {
    final level = tile * .46;
    const peak = _cells ~/ 2 + 1;

    // Faces are mixed into the background so the trail stays readable.
    Color shade(Color base, Color toward, double amount) =>
        Color.lerp(background, Color.lerp(base, toward, amount), .62)!;

    Offset point(int i, int j, int h) => origin.translate(
      (i - j) * tile / 2,
      (i + j) * tile / 4 - h * level + peak * level,
    );

    void face(List<Offset> corners, Color fill) => canvas.drawPath(
      Path()..addPolygon(corners, true),
      Paint()..color = fill,
    );

    // Back to front, so nearer blocks cover farther ones.
    for (var depth = 0; depth <= (_cells - 1) * 2; depth++) {
      for (var i = 0; i < _cells; i++) {
        final j = depth - i;
        if (j < 0 || j >= _cells) continue;
        final di = (i - _cells ~/ 2).abs();
        final dj = (j - _cells ~/ 2).abs();
        // Stepped cone with a fixed pattern of dents.
        var h = peak - (di > dj ? di : dj) - (di < dj ? di : dj) ~/ 2;
        if (h < peak && (i * 7 + j * 5 + variant * 3) % 4 == 0) h--;
        if (h <= 0) continue;

        final base = h >= peak - 1
            ? Colors.white
            : h == 1
            ? const Color(0xFF2FA36B)
            : color;
        face([
          point(i, j, h),
          point(i + 1, j, h),
          point(i + 1, j + 1, h),
          point(i, j + 1, h),
        ], shade(base, Colors.white, .16));
        face([
          point(i, j + 1, h),
          point(i + 1, j + 1, h),
          point(i + 1, j + 1, 0),
          point(i, j + 1, 0),
        ], shade(base, Colors.black, .18));
        face([
          point(i + 1, j + 1, h),
          point(i + 1, j, h),
          point(i + 1, j, 0),
          point(i + 1, j + 1, 0),
        ], shade(base, Colors.black, .38));
      }
    }
  }

  @override
  bool shouldRepaint(_MountainPainter old) =>
      old.color != color || old.background != background;
}

/// Dotted trail between two stops.
class _Connector extends StatelessWidget {
  const _Connector({required this.from, required this.to, required this.done});

  final double from;
  final double to;
  final bool done;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 34,
    child: CustomPaint(
      painter: _ConnectorPainter(
        from,
        to,
        done ? AppColors.green : context.colors.muted,
      ),
    ),
  );
}

class _ConnectorPainter extends CustomPainter {
  const _ConnectorPainter(this.from, this.to, this.color);

  final double from;
  final double to;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Same mapping Align uses for a 170-wide node.
    double x(double a) => size.width / 2 + a * (size.width - 170) / 2;
    final path = Path()
      ..moveTo(x(from), 0)
      ..cubicTo(
        x(from),
        size.height * .6,
        x(to),
        size.height * .4,
        x(to),
        size.height,
      );
    final paint = Paint()..color = color;
    for (final metric in path.computeMetrics()) {
      for (var d = 4.0; d < metric.length; d += 12) {
        canvas.drawCircle(metric.getTangentForOffset(d)!.position, 3.5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_ConnectorPainter old) =>
      old.from != from || old.to != to || old.color != color;
}
