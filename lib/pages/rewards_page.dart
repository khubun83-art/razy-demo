import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../data/courses.dart';
import '../state/progress.dart';
import '../theme.dart';
import '../widgets/smooth_page_route.dart';
import 'certificate_page.dart';
import 'shop_page.dart';

class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final unlocked = progress.unlockedAchievements.map((a) => a.id).toSet();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _shopCard(context, progress),
        const SizedBox(height: 12),
        _goalCard(context, progress),
        _title('ใบประกาศนียบัตร'),
        for (final c in courses) _certificateRow(context, progress, c),
        _title('รางวัลเรียนต่อเนื่อง'),
        for (final m in LearnerProgress.streakMilestones.entries)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: cardDecoration(context),
            child: Material(
              type: MaterialType.transparency,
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
          ),
        _title('ความสำเร็จ'),
        Text(
          'ปลดล็อกแล้ว ${unlocked.length} / ${achievements.length}',
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 12),
        GridView(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            // Just tall enough for the badge and its text, which grows with
            // the phone's text size.
            mainAxisExtent: 104 + MediaQuery.textScalerOf(context).scale(72),
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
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
                    Text(
                      a.hidden && !unlocked.contains(a.id) ? '???' : a.title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      a.hidden && !unlocked.contains(a.id)
                          ? 'เหรียญตราลับ ลองค้นหาดู'
                          : a.description,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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

  /// The learner's display name for the certificate.
  static String _name() {
    final name = Firebase.apps.isNotEmpty
        ? FirebaseAuth.instance.currentUser?.displayName
        : null;
    return name != null && name.isNotEmpty ? name : 'ผู้เรียน';
  }

  Widget _shopCard(BuildContext context, LearnerProgress progress) => Semantics(
    button: true,
    child: GestureDetector(
      onTap: () =>
          Navigator.of(context).push(SmoothPageRoute(const ShopPage())),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: cardDecoration(context),
        child: Row(
          children: [
            const Icon(
              Icons.storefront_rounded,
              color: AppColors.accent,
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ร้านค้า', style: TextStyle(fontSize: 17)),
                  Text(
                    'ใช้เหรียญแลกกรอบรูปและสีการ์ดโปรไฟล์',
                    style: TextStyle(color: context.colors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.monetization_on_rounded, color: AppColors.yellow),
            const SizedBox(width: 4),
            Text('${progress.coins}', style: const TextStyle(fontSize: 17)),
          ],
        ),
      ),
    ),
  );

  Widget _certificateRow(
    BuildContext context,
    LearnerProgress progress,
    Course c,
  ) {
    final done = progress.completedCount(c.id) >= c.lessons.length;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: cardDecoration(context, border: done ? c.color : null),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          leading: Icon(
            done ? Icons.workspace_premium_rounded : Icons.lock_rounded,
            color: done ? c.color : null,
          ),
          title: Text('${c.name} · ${c.lessons.length} บท'),
          subtitle: Text(
            done
                ? 'จบคอร์สแล้ว ดูและแชร์ใบประกาศ'
                : 'เรียนให้ครบ ${progress.completedCount(c.id)}/${c.lessons.length} บท',
          ),
          trailing: done ? const Icon(Icons.chevron_right_rounded) : null,
          onTap: done
              ? () => Navigator.of(context).push(
                  SmoothPageRoute(CertificatePage(course: c, name: _name())),
                )
              : null,
        ),
      ),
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
                              : AppColors.accent,
                          backgroundColor: context.colors.surfaceHigh,
                        ),
                      ),
                      Icon(
                        progress.goalReachedToday
                            ? Icons.check_rounded
                            : Icons.flag_rounded,
                        color: progress.goalReachedToday
                            ? AppColors.green
                            : AppColors.accent,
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
