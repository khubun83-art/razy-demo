import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state/progress.dart';
import '../theme.dart';
import '../widgets/course_picker.dart';
import '../widgets/lesson_path.dart';
import '../widgets/smooth_page_route.dart';
import '../widgets/sunny_scene.dart';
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
              HomeColors.coral,
              '${progress.streak} วัน',
            ),
            const SizedBox(width: 10),
            _Pill(
              Icons.favorite_rounded,
              HomeColors.rose,
              '${progress.hearts}/${LearnerProgress.maxHearts}',
            ),
            const SizedBox(width: 10),
            _Pill(Icons.bolt_rounded, HomeColors.teal, '${progress.xp} XP'),
          ],
        ),
        const SizedBox(height: 14),
        _Hero(progress: progress),
        const SizedBox(height: 14),
        _GoalCard(progress: progress),
        const SizedBox(height: 14),
        const CoursePicker(),
        const SizedBox(height: 24),
        LessonPath(course: progress.course),
      ],
    );
  }
}

/// A chunky block with a darker bottom edge, like a game button.
BoxDecoration _block(Color color, {double radius = 18}) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(radius),
  boxShadow: [
    BoxShadow(color: AppColors.darken(color), offset: const Offset(0, 5)),
  ],
);

/// Today's XP against the daily goal.
class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.progress});

  final LearnerProgress progress;

  @override
  Widget build(BuildContext context) {
    final done = progress.goalReachedToday;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _block(done ? HomeColors.teal : HomeColors.sun),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: done ? Colors.white : HomeColors.ink),
        child: Row(
          children: [
            Icon(
              done ? Icons.emoji_events_rounded : Icons.flag_rounded,
              size: 34,
              color: done ? Colors.white : HomeColors.ink,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'เป้าหมาย ${math.min(progress.xpToday, progress.dailyGoal)}/${progress.dailyGoal} XP',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  TweenAnimationBuilder<double>(
                    tween: Tween(
                      begin: 0,
                      end: (progress.xpToday / progress.dailyGoal).clamp(
                        0.0,
                        1.0,
                      ),
                    ),
                    duration: const Duration(milliseconds: 600),
                    builder: (context, v, _) => ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: v,
                        minHeight: 12,
                        color: done ? Colors.white : HomeColors.coral,
                        backgroundColor: Colors.black.withValues(alpha: .18),
                      ),
                    ),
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

class _Pill extends StatelessWidget {
  const _Pill(this.icon, this.color, this.value);

  final IconData icon;
  final Color color;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: _block(color, radius: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// razybot out in the sun, with what to do next in a speech bubble.
class _Hero extends StatelessWidget {
  const _Hero({required this.progress});

  final LearnerProgress progress;

  @override
  Widget build(BuildContext context) {
    final course = progress.course;
    final next = progress.nextLessonIndex(course);
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: CustomPaint(
        painter: SunnyScenePainter(
          night: Theme.of(context).brightness == Brightness.dark,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 44, 14, 14),
          child: Column(
            children: [
              // razybot beside its speech bubble keeps the scene short, so the
              // lesson path stays in reach.
              Row(
                children: [
                  Image.asset(AppColors.logo, width: 108, height: 108),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                          bottomLeft: Radius.circular(4),
                        ),
                      ),
                      child: DefaultTextStyle.merge(
                        style: const TextStyle(color: HomeColors.ink),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              progress.studiedToday
                                  ? 'วันนี้เรียนแล้ว เก่งมาก!'
                                  : 'มาสร้างบอทกันต่อ!',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              next < 0
                                  ? 'เรียนครบคอร์สแล้ว'
                                  : 'บทต่อไป: ${course.lessons[next].title}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: HomeColors.ink,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: Colors.white),
                  child: Row(
                    children: [
                      Text('เลเวล ${progress.level}'),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value:
                                progress.xpIntoLevel /
                                LearnerProgress.xpPerLevel,
                            minHeight: 12,
                            color: HomeColors.sun,
                            backgroundColor: Colors.white24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${progress.xpIntoLevel}/${LearnerProgress.xpPerLevel}',
                      ),
                    ],
                  ),
                ),
              ),
              if (next >= 0) ...[
                const SizedBox(height: 14),
                _BigButton(
                  label: 'เรียนต่อ',
                  onTap: () => Navigator.of(context).push(
                    SmoothPageRoute(
                      GuidePage(course: course, lesson: course.lessons[next]),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  const _BigButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: _block(HomeColors.coral),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
