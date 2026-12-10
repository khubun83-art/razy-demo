import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/courses.dart';
import '../data/discord_docs.dart';
import '../pages/docs_page.dart';
import '../pages/guide_page.dart';
import '../pages/lesson_page.dart';
import '../state/progress.dart';
import '../theme.dart';
import 'smooth_page_route.dart';

/// The course as units of lessons on a timeline. Every lesson has two stops:
/// read its document, then practise.
class LessonPath extends StatelessWidget {
  const LessonPath({super.key, required this.course});

  final Course course;

  static const _perUnit = 5;

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final next = progress.nextLessonIndex(course);
    final stops = <_Stop>[];
    if (course.id == pythonCourse.id) {
      final readAll = List.generate(
        discordDocs.length,
        (i) => progress.hasRead('doc-$i'),
      ).every((read) => read);
      stops.add(
        _Stop(
          key: const ValueKey('chapter-0'),
          icon: Icons.auto_stories_rounded,
          title: 'บท 0: รู้จัก discord.py',
          subtitle: 'อ่านทีละขั้น',
          done: readAll,
          unlocked: true,
          current: false,
          locked: '',
          page: () => const DocsPage(),
        ),
      );
    }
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

    // Chapter 0 is the only stop that is not part of a lesson pair.
    final intro = course.id == pythonCourse.id ? 1 : 0;
    final units = (course.lessons.length / _perUnit).ceil();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (intro == 1) _Rows([stops.first]),
        for (var u = 0; u < units; u++) ...[
          const SizedBox(height: 14),
          _UnitHeader(
            number: u + 1,
            from: u * _perUnit + 1,
            to: math.min((u + 1) * _perUnit, course.lessons.length),
            done: course.lessons
                .skip(u * _perUnit)
                .take(_perUnit)
                .where((l) => progress.isCompleted(course.id, l.id))
                .length,
            color: course.color,
          ),
          const SizedBox(height: 8),
          _Rows(
            stops.sublist(
              intro + u * _perUnit * 2,
              math.min(intro + (u + 1) * _perUnit * 2, stops.length),
            ),
          ),
        ],
      ],
    );
  }
}

/// A unit's title bar. They take turns being dark and light.
class _UnitHeader extends StatelessWidget {
  const _UnitHeader({
    required this.number,
    required this.from,
    required this.to,
    required this.done,
    required this.color,
  });

  final int number;
  final int from;
  final int to;
  final int done;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = number.isOdd;
    final ink = dark ? Colors.white : colors.text;
    final total = to - from + 1;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: dark
          ? BoxDecoration(
              color: const Color(0xFF1B1F27),
              borderRadius: BorderRadius.circular(16),
            )
          : cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'หน่วยที่ $number · บท $from–$to',
                  style: TextStyle(color: ink, fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '$done/$total',
                style: TextStyle(color: ink.withValues(alpha: .7)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: done / total,
              minHeight: 4,
              color: done == total ? AppColors.green : color,
              backgroundColor: ink.withValues(alpha: .12),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stops of one unit in a single card, joined by a line.
class _Rows extends StatelessWidget {
  const _Rows(this.stops);

  final List<_Stop> stops;

  @override
  Widget build(BuildContext context) => Container(
    decoration: cardDecoration(context),
    clipBehavior: Clip.antiAlias,
    child: Material(
      type: MaterialType.transparency,
      child: Column(
        children: [
          for (var i = 0; i < stops.length; i++)
            _Node(stop: stops[i], first: i == 0, last: i == stops.length - 1),
        ],
      ),
    ),
  );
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
  const _Node({required this.stop, required this.first, required this.last});

  final _Stop stop;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fill = stop.done
        ? AppColors.green
        : stop.current
        ? AppColors.accent
        : colors.surfaceHigh;
    final line = stop.done ? AppColors.green : colors.outline;
    return InkWell(
      key: stop.key,
      onTap: () {
        if (!stop.unlocked) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(stop.locked)));
          return;
        }
        Navigator.of(context).push(SmoothPageRoute(stop.page()));
      },
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 60,
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      width: 2,
                      color: first ? Colors.transparent : colors.outline,
                    ),
                  ),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: fill,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      stop.done
                          ? Icons.check_rounded
                          : stop.unlocked
                          ? stop.icon
                          : Icons.lock_rounded,
                      size: 17,
                      color: stop.done || stop.current
                          ? Colors.white
                          : colors.muted,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      width: 2,
                      color: last ? Colors.transparent : line,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stop.title,
                      style: TextStyle(
                        color: stop.unlocked ? colors.text : colors.muted,
                        fontSize: 14,
                        fontWeight: stop.current
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    Text(
                      stop.subtitle,
                      style: TextStyle(color: colors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right_rounded, color: colors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
