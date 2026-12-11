import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/en_titles.dart';
import '../data/lang.dart';
import '../state/progress.dart';
import '../theme.dart';
import '../widgets/course_picker.dart';
import '../widgets/lesson_path.dart';
import '../widgets/primary_button.dart';
import '../widgets/smooth_page_route.dart';
import 'dev_portal_page.dart';
import '../widgets/event_banner.dart';
import 'guide_page.dart';
import 'token_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'razybot',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Mitr',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            // Shrinks rather than overflows on narrow screens or big text.
            Flexible(
              flex: 3,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  children: [
                    _Stat(
                      Icons.local_fire_department_rounded,
                      AppColors.orange,
                      tr(
                        context,
                        '${progress.streak} วัน',
                        '${progress.streak}d',
                      ),
                    ),
                    const SizedBox(width: 14),
                    _Stat(
                      Icons.favorite_rounded,
                      AppColors.pink,
                      '${progress.hearts}/${LearnerProgress.maxHearts}',
                    ),
                    const SizedBox(width: 14),
                    _Stat(
                      Icons.bolt_rounded,
                      AppColors.accent,
                      '${progress.xp} XP',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const EventBanner(),
        const SizedBox(height: 16),
        _Next(progress: progress),
        const SizedBox(height: 8),
        // Two halves, so they line up with the course boxes below.
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    Navigator.of(context)
                        .push(SmoothPageRoute(const DevPortalPage())),
                icon: const Icon(Icons.smart_toy_rounded, size: 18),
                label: Text(tr(context, 'วิธีสร้างบอท', 'Make a bot')),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    Navigator.of(context)
                        .push(SmoothPageRoute(const TokenPage())),
                icon: const Icon(Icons.key_rounded, size: 18),
                label: Text(tr(context, 'ใส่ Token', 'Add token')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const CoursePicker(),
        const SizedBox(height: 24),
        LessonPath(course: progress.course),
      ],
    );
  }
}

/// A small number with its icon, no box around it.
class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.color, this.value);

  final IconData icon;
  final Color color;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(width: 4),
      Text(
        value,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    ],
  );
}

/// Today's goal as bricks that fill up, five XP each.
class _GoalBricks extends StatelessWidget {
  const _GoalBricks({required this.progress});

  final LearnerProgress progress;

  @override
  Widget build(BuildContext context) {
    final count = (progress.dailyGoal / 5).ceil().clamp(1, 10);
    final filled = progress.xpToday / progress.dailyGoal * count;
    final done = progress.goalReachedToday;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: _Brick(
                  fill: (filled - i).clamp(0.0, 1.0),
                  color: done ? AppColors.green : AppColors.accent,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${tr(context, 'เป้าหมาย', 'Goal')} '
          '${math.min(progress.xpToday, progress.dailyGoal)}/${progress.dailyGoal} XP'
          '   ${tr(context, 'เลเวล', 'Level')} ${progress.level}',
          style: TextStyle(color: context.colors.muted, fontSize: 12),
        ),
      ],
    );
  }
}

/// One block with studs on top, like the ones bots are built from.
class _Brick extends StatelessWidget {
  const _Brick({required this.fill, required this.color});

  final double fill;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final face = Color.lerp(context.colors.surfaceHigh, color, fill)!;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var i = 0; i < 2; i++)
              Container(
                width: 8,
                height: 4,
                decoration: BoxDecoration(
                  color: face,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(2),
                  ),
                ),
              ),
          ],
        ),
        Container(
          height: 14,
          decoration: BoxDecoration(
            color: face,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ],
    );
  }
}

/// What to do next, with razybot beside it.
class _Next extends StatelessWidget {
  const _Next({required this.progress});

  final LearnerProgress progress;

  @override
  Widget build(BuildContext context) {
    final course = progress.course;
    final next = progress.nextLessonIndex(course);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    progress.studiedToday
                        ? tr(
                            context,
                            'วันนี้เรียนแล้ว เก่งมาก!',
                            'Done for today. Nice!',
                          )
                        : tr(
                            context,
                            'มาสร้างบอทกันต่อ!',
                            "Let's keep building!",
                          ),
                    style: TextStyle(color: context.colors.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    next < 0
                        ? tr(context, 'เรียนครบคอร์สแล้ว', 'Course finished')
                        : trTitle(context, course.lessons[next].title),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Mitr',
                      fontSize: 26,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Image.asset(AppColors.logo, width: 96, height: 96),
          ],
        ),
        const SizedBox(height: 14),
        _GoalBricks(progress: progress),
        if (next >= 0) ...[
          const SizedBox(height: 14),
          PrimaryButton(
            label: tr(context, 'เรียนต่อ', 'Continue'),
            onPressed: () => Navigator.of(context).push(
              SmoothPageRoute(
                GuidePage(course: course, lesson: course.lessons[next]),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
