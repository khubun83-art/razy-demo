import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state/progress.dart';
import '../theme.dart';
import '../widgets/course_picker.dart';
import '../widgets/lesson_path.dart';
import '../widgets/smooth_page_route.dart';
import 'guide_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Row(
          children: [
            _Pill(
              Icons.local_fire_department_rounded,
              AppColors.orange,
              '${progress.streak} วัน',
            ),
            const SizedBox(width: 8),
            _Pill(
              Icons.favorite_rounded,
              AppColors.pink,
              '${progress.hearts}/${LearnerProgress.maxHearts}',
            ),
            const SizedBox(width: 8),
            _Pill(Icons.bolt_rounded, AppColors.yellow, '${progress.xp} XP'),
          ],
        ),
        const SizedBox(height: 10),
        _GoalBar(progress: progress),
        const SizedBox(height: 14),
        _Hero(progress: progress),
        const SizedBox(height: 14),
        const CoursePicker(),
        const SizedBox(height: 24),
        LessonPath(course: progress.course),
      ],
    );
  }
}

/// Today's XP against the daily goal.
class _GoalBar extends StatelessWidget {
  const _GoalBar({required this.progress});

  final LearnerProgress progress;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(
        progress.goalReachedToday
            ? Icons.check_circle_rounded
            : Icons.flag_rounded,
        size: 18,
        color: progress.goalReachedToday ? AppColors.green : AppColors.purple,
      ),
      const SizedBox(width: 8),
      Expanded(
        child: TweenAnimationBuilder<double>(
          tween: Tween(
            begin: 0,
            end: (progress.xpToday / progress.dailyGoal).clamp(0.0, 1.0),
          ),
          duration: const Duration(milliseconds: 600),
          builder: (context, v, _) => ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: v,
              minHeight: 8,
              color: progress.goalReachedToday
                  ? AppColors.green
                  : AppColors.purple,
              backgroundColor: context.colors.surfaceHigh,
            ),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Text(
        'เป้าหมาย ${math.min(progress.xpToday, progress.dailyGoal)}/${progress.dailyGoal} XP',
        style: TextStyle(color: context.colors.muted, fontSize: 12),
      ),
    ],
  );
}

class _Pill extends StatelessWidget {
  const _Pill(this.icon, this.color, this.value);

  final IconData icon;
  final Color color;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: cardDecoration(context),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Hero extends StatelessWidget {
  const _Hero({required this.progress});

  final LearnerProgress progress;

  @override
  Widget build(BuildContext context) {
    final course = progress.course;
    final next = progress.nextLessonIndex(course);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.brand,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white24, width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0xFF2E2A8A), offset: Offset(0, 7)),
          BoxShadow(
            color: Color(0x554F46E5),
            blurRadius: 22,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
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
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        next < 0
                            ? 'เรียนครบคอร์สแล้ว'
                            : 'บทต่อไป: ${course.lessons[next].title}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Image.asset(
                  'image/Friendly blue-purple robot on transparency.png',
                  width: 92,
                  height: 92,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text('เลเวล ${progress.level}'),
                const SizedBox(width: 10),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress.xpIntoLevel / LearnerProgress.xpPerLevel,
                      minHeight: 10,
                      color: AppColors.yellow,
                      backgroundColor: Colors.black26,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('${progress.xpIntoLevel}/${LearnerProgress.xpPerLevel}'),
              ],
            ),
            if (next >= 0) ...[
              const SizedBox(height: 14),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.purpleDark,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => Navigator.of(context).push(
                  SmoothPageRoute(
                    GuidePage(course: course, lesson: course.lessons[next]),
                  ),
                ),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('เรียนต่อ'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
