import 'package:flutter/material.dart';

import '../data/courses.dart';
import '../pages/lesson_page.dart';
import '../state/progress.dart';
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
        for (var i = 0; i < course.lessons.length; i++)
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
                    LessonPage(course: course, lesson: course.lessons[i]),
                  ),
                );
              },
            ),
          ),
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
    // The path appears on both the light Home tab and the dark Lessons tab,
    // so each node carries its own white label card.
    final fill = done
        ? const Color(0xFF19A765)
        : unlocked
        ? color
        : const Color(0xFF94A3B8);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: InkWell(
        key: ValueKey('lesson-${lesson.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: 190,
          child: Column(
            children: [
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: current ? const Color(0xFF8D36F2) : Colors.white,
                    width: current ? 5 : 3,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      offset: Offset(0, 5),
                      blurRadius: 4,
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
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      lesson.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF15213A),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      lesson.subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF71809A),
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
