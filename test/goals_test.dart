import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/courses.dart';
import 'package:razybot/pages/rewards_page.dart';
import 'package:razybot/state/progress.dart';

void main() {
  void study(LearnerProgress p, int lesson) =>
      p.completeLesson(pythonCourse, pythonCourse.lessons[lesson], mistakes: 1);

  test('XP earned today counts toward the daily goal', () {
    final p = LearnerProgress(clock: () => DateTime(2026, 12, 9, 10));
    expect(p.dailyGoal, 20);
    expect(p.xpToday, 0);
    study(p, 0); // 10 XP, one mistake so no perfect bonus
    expect(p.xpToday, 10);
    p.completeChallenge('ping');
    expect(p.xpToday, 25);
    expect(p.goalReachedToday, isTrue);
  });

  test('reaching the goal pays a bonus once a day', () {
    var now = DateTime(2026, 12, 9, 10);
    final p = LearnerProgress(clock: () => now);
    expect(
      p
          .completeLesson(pythonCourse, pythonCourse.lessons[0], mistakes: 1)
          .goalBonus,
      0,
    );
    final reached = p.completeLesson(
      pythonCourse,
      pythonCourse.lessons[1],
      mistakes: 1,
    );
    expect(reached.goalBonus, LearnerProgress.dailyBonus);
    expect(p.xp, 10 + 10 + LearnerProgress.dailyBonus);
    expect(
      p
          .completeLesson(pythonCourse, pythonCourse.lessons[2], mistakes: 1)
          .goalBonus,
      0,
    );

    now = DateTime(2026, 12, 10, 9);
    expect(p.xpToday, 0);
    expect(p.goalReachedToday, isFalse);
    study(p, 3);
    expect(
      p
          .completeLesson(pythonCourse, pythonCourse.lessons[4], mistakes: 1)
          .goalBonus,
      LearnerProgress.dailyBonus,
    );
  });

  test('the goal can be 10, 20 or 50 and nothing else', () {
    final p = LearnerProgress();
    p.setDailyGoal(50);
    expect(p.dailyGoal, 50);
    p.setDailyGoal(7);
    expect(p.dailyGoal, 50);
  });

  test('a streak milestone pays once', () {
    var now = DateTime(2026, 12, 1, 10);
    final p = LearnerProgress(clock: () => now);
    var rewards = <(int, int)>[];
    for (var day = 0; day < 3; day++) {
      now = DateTime(2026, 12, 1 + day, 10);
      final r = p.completeLesson(
        pythonCourse,
        pythonCourse.lessons[day],
        mistakes: 1,
      );
      rewards = r.streakRewards;
    }
    expect(rewards, [(3, 10)]);
    // Miss days, rebuild a 3 day streak: no second payment.
    now = DateTime(2026, 12, 10, 10);
    for (var day = 0; day < 3; day++) {
      now = DateTime(2026, 12, 10 + day, 10);
      final r = p.completeLesson(
        pythonCourse,
        pythonCourse.lessons[3 + day],
        mistakes: 1,
      );
      expect(r.streakRewards, isEmpty);
    }
  });

  test('goal and rewards are saved with the learner', () async {
    final clock = DateTime(2026, 12, 9, 10);
    final store = MemoryProgressStore();
    final p = LearnerProgress(store: store, clock: () => clock);
    p.setDailyGoal(10);
    study(p, 0);
    final back = LearnerProgress(store: store, clock: () => clock);
    await back.load();
    expect(back.dailyGoal, 10);
    expect(back.xpToday, 10);
    expect(back.goalReachedToday, isTrue);
  });

  testWidgets('the rewards page shows the goal and milestones', (tester) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final p = LearnerProgress(clock: () => DateTime(2026, 12, 9, 10));
    study(p, 0);
    await tester.pumpWidget(
      ProgressScope(
        progress: p,
        child: const MaterialApp(home: Scaffold(body: RewardsPage())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('เป้าหมายวันนี้'), findsOneWidget);
    expect(find.text('10 / 20 XP'), findsOneWidget);
    expect(find.text('เรียนต่อเนื่อง 3 วัน'), findsWidgets);
    expect(find.text('+10 XP'), findsOneWidget);

    await tester.tap(find.text('50 XP'));
    await tester.pumpAndSettle();
    expect(p.dailyGoal, 50);
  });
}
