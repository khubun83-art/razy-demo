import 'package:flutter/material.dart';

import '../data/courses.dart';
import '../pages/guide_page.dart';
import '../state/progress.dart';
import '../theme.dart';
import 'smooth_page_route.dart';

/// Winding path of lesson nodes. A lesson opens once the one before it is done.
class LessonPath extends StatelessWidget {
  const LessonPath({super.key, required this.course});

  final Course course;

  static const _offsets = [0.0, 0.45, 0.0, -0.45];

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final next = progress.nextLessonIndex(course);
    return Column(
      children: [
        for (var i = 0; i < course.lessons.length; i++) ...[
          if (i > 0)
            _Connector(
              from: _offsets[(i - 1) % _offsets.length],
              to: _offsets[i % _offsets.length],
              done: progress.isCompleted(course.id, course.lessons[i - 1].id),
            ),
          Align(
            alignment: Alignment(_offsets[i % _offsets.length], 0),
            child: _Node(
              lesson: course.lessons[i],
              color: course.color,
              done: progress.isCompleted(course.id, course.lessons[i].id),
              unlocked: progress.isUnlocked(course, i),
              current: i == next,
              onTap: () {
                if (!progress.isUnlocked(course, i)) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('เรียนบทก่อนหน้าให้จบเพื่อปลดล็อก'),
                      ),
                    );
                  return;
                }
                Navigator.of(context).push(
                  SmoothPageRoute(
                    GuidePage(course: course, lesson: course.lessons[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({
    required this.lesson,
    required this.color,
    required this.done,
    required this.unlocked,
    required this.current,
    required this.onTap,
  });

  final Lesson lesson;
  final Color color;
  final bool done;
  final bool unlocked;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fill = done
        ? AppColors.green
        : unlocked
        ? color
        : AppColors.surfaceHigh;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        key: ValueKey('lesson-${lesson.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: 190,
          child: Column(
            children: [
              Container(
                width: 78,
                height: 74,
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(28),
                  border: current
                      ? Border.all(color: Colors.white, width: 3)
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darken(fill),
                      offset: const Offset(0, 7),
                    ),
                    if (current)
                      BoxShadow(
                        color: color.withValues(alpha: .6),
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                  ],
                ),
                child: Icon(
                  done
                      ? Icons.check_rounded
                      : unlocked
                      ? lesson.icon
                      : Icons.lock_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: current ? color : AppColors.outline,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      lesson.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      lesson.subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dotted curve between two nodes.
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
        done ? AppColors.green : AppColors.outline,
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
    // Same mapping Align uses for a 190-wide node.
    double x(double a) => size.width / 2 + a * (size.width - 190) / 2;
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
