import 'dart:math' as math;

import 'package:flutter/material.dart';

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
            _Stat(
              Icons.local_fire_department_rounded,
              AppColors.orange,
              '${progress.streak} วัน',
            ),
            const SizedBox(width: 14),
            _Stat(
              Icons.favorite_rounded,
              AppColors.pink,
              '${progress.hearts}/${LearnerProgress.maxHearts}',
            ),
            const SizedBox(width: 14),
            _Stat(Icons.bolt_rounded, AppColors.accent, '${progress.xp} XP'),
          ],
        ),
        const SizedBox(height: 12),
        const EventBanner(),
        const SizedBox(height: 8),
        _Hero(progress: progress),
        const SizedBox(height: 12),
        _GoalCard(progress: progress),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    Navigator.of(context)
                        .push(SmoothPageRoute(const DevPortalPage())),
                icon: const Icon(Icons.smart_toy_rounded),
                label: const Text('วิธีสร้างบอท'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    Navigator.of(context)
                        .push(SmoothPageRoute(const TokenPage())),
                icon: const Icon(Icons.key_rounded),
                label: const Text('ใส่ Token'),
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

Widget _bar(BuildContext context, double value, Color color) => ClipRRect(
  borderRadius: BorderRadius.circular(4),
  child: LinearProgressIndicator(
    value: value,
    minHeight: 6,
    color: color,
    backgroundColor: context.colors.surfaceHigh,
  ),
);

/// Today's XP against the daily goal.
class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.progress});

  final LearnerProgress progress;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: cardDecoration(context),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'เป้าหมาย ${math.min(progress.xpToday, progress.dailyGoal)}/${progress.dailyGoal} XP',
                style: const TextStyle(fontSize: 13),
              ),
            ),
            if (progress.goalReachedToday)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.green,
                size: 18,
              ),
          ],
        ),
        const SizedBox(height: 10),
        _bar(
          context,
          (progress.xpToday / progress.dailyGoal).clamp(0.0, 1.0),
          progress.goalReachedToday ? AppColors.green : AppColors.accent,
        ),
      ],
    ),
  );
}

/// What to do next, with razybot beside it.
class _Hero extends StatelessWidget {
  const _Hero({required this.progress});

  final LearnerProgress progress;

  @override
  Widget build(BuildContext context) {
    final course = progress.course;
    final next = progress.nextLessonIndex(course);
    final muted = TextStyle(color: context.colors.muted, fontSize: 13);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(context),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      progress.studiedToday
                          ? 'วันนี้เรียนแล้ว เก่งมาก!'
                          : 'มาสร้างบอทกันต่อ!',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      next < 0
                          ? 'เรียนครบคอร์สแล้ว'
                          : 'บทต่อไป: ${course.lessons[next].title}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ],
                ),
              ),
              Image.asset(AppColors.logo, width: 76, height: 76),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text('เลเวล ${progress.level}', style: muted),
              const SizedBox(width: 10),
              Expanded(
                child: _bar(
                  context,
                  progress.xpIntoLevel / LearnerProgress.xpPerLevel,
                  context.colors.text,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${progress.xpIntoLevel}/${LearnerProgress.xpPerLevel}',
                style: muted,
              ),
            ],
          ),
          if (next >= 0) ...[
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'เรียนต่อ',
              onPressed: () => Navigator.of(context).push(
                SmoothPageRoute(
                  GuidePage(course: course, lesson: course.lessons[next]),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
