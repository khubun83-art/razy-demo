import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state/progress.dart';
import '../theme.dart';

class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final unlocked = progress.unlockedAchievements.map((a) => a.id).toSet();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _goalCard(context, progress),
        _title('รางวัลเรียนต่อเนื่อง'),
        for (final m in LearnerProgress.streakMilestones.entries)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: cardDecoration(context),
            child: ListTile(
              dense: true,
              leading: Icon(
                progress.isStreakPaid(m.key)
                    ? Icons.check_circle_rounded
                    : Icons.local_fire_department_rounded,
                color: progress.isStreakPaid(m.key)
                    ? AppColors.green
                    : AppColors.orange,
              ),
              title: Text('เรียนต่อเนื่อง ${m.key} วัน'),
              trailing: Text('+${m.value} XP'),
            ),
          ),
        _title('ความสำเร็จ'),
        Text(
          'ปลดล็อกแล้ว ${unlocked.length} / ${achievements.length}',
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: .9,
          children: [
            for (final a in achievements)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: cardDecoration(
                  context,
                  border: unlocked.contains(a.id) ? a.color : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: unlocked.contains(a.id)
                          ? a.color
                          : context.colors.surfaceHigh,
                      child: Icon(
                        unlocked.contains(a.id) ? a.icon : Icons.lock_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(a.title, textAlign: TextAlign.center),
                    Text(
                      a.description,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(
                        color: context.colors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Text(text, style: const TextStyle(fontSize: 17)),
  );

  Widget _goalCard(BuildContext context, LearnerProgress progress) {
    final value = (progress.xpToday / progress.dailyGoal).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(
        context,
        border: progress.goalReachedToday ? AppColors.green : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: value),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOut,
                builder: (context, v, _) => SizedBox(
                  width: 72,
                  height: 72,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: v,
                          strokeWidth: 8,
                          strokeCap: StrokeCap.round,
                          color: progress.goalReachedToday
                              ? AppColors.green
                              : AppColors.purple,
                          backgroundColor: context.colors.surfaceHigh,
                        ),
                      ),
                      Icon(
                        progress.goalReachedToday
                            ? Icons.check_rounded
                            : Icons.flag_rounded,
                        color: progress.goalReachedToday
                            ? AppColors.green
                            : AppColors.purple,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'เป้าหมายวันนี้',
                      style: TextStyle(fontSize: 17),
                    ),
                    Text(
                      '${math.min(progress.xpToday, progress.dailyGoal)} / ${progress.dailyGoal} XP',
                      style: const TextStyle(fontSize: 20),
                    ),
                    Text(
                      progress.goalReachedToday
                          ? 'ครบแล้ว! ได้โบนัส ${LearnerProgress.dailyBonus} XP'
                          : 'ครบเป้าวันนี้ได้โบนัส ${LearnerProgress.dailyBonus} XP',
                      style: TextStyle(
                        color: context.colors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final goal in LearnerProgress.goalChoices)
                ChoiceChip(
                  label: Text('$goal XP'),
                  selected: progress.dailyGoal == goal,
                  onSelected: (_) => progress.setDailyGoal(goal),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
