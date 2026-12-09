import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/courses.dart';
import 'package:razybot/data/shop.dart';
import 'package:razybot/state/progress.dart';

void main() {
  final gold = shopItem('frame-gold')!;
  final sunset = shopItem('card-sunset')!;

  LearnerProgress rich() {
    final p = LearnerProgress();
    for (final lesson in pythonCourse.lessons.take(6)) {
      p.completeLesson(pythonCourse, lesson, mistakes: 0);
    }
    return p;
  }

  test('every XP earned is also a coin', () {
    final p = LearnerProgress();
    expect(p.coins, 0);
    final r = p.completeLesson(
      pythonCourse,
      pythonCourse.lessons[0],
      mistakes: 0,
    );
    expect(p.coins, p.xp);
    expect(p.coins, r.xpEarned + r.goalBonus);
  });

  test('buying spends coins but never XP, and equips the item', () {
    final p = rich();
    final xp = p.xp;
    final coins = p.coins;
    expect(coins, greaterThanOrEqualTo(gold.price));
    expect(p.buy(gold), isTrue);
    expect(p.coins, coins - gold.price);
    expect(p.xp, xp);
    expect(p.owns(gold.id), isTrue);
    expect(p.equipped(ShopKind.frame), gold);
  });

  test('cannot buy twice or without enough coins', () {
    final p = LearnerProgress();
    expect(p.buy(gold), isFalse);
    final r = rich();
    expect(r.buy(gold), isTrue);
    final left = r.coins;
    expect(r.buy(gold), isFalse);
    expect(r.coins, left);
  });

  test('equip needs ownership; one item per kind; unequip empties it', () {
    final p = rich();
    p.equip(sunset);
    expect(p.equipped(ShopKind.card), isNull);
    p.buy(gold);
    p.buy(sunset);
    expect(p.equipped(ShopKind.frame), gold);
    expect(p.equipped(ShopKind.card), sunset);
    p.unequip(ShopKind.frame);
    expect(p.equipped(ShopKind.frame), isNull);
    expect(p.owns(gold.id), isTrue);
    p.equip(gold);
    expect(p.equipped(ShopKind.frame), gold);
  });

  test(
    'coins, items and badges are saved; old saves start with coins = XP',
    () async {
      final store = MemoryProgressStore();
      final p = LearnerProgress();
      await p.useStore(store);
      for (final lesson in pythonCourse.lessons.take(6)) {
        p.completeLesson(pythonCourse, lesson, mistakes: 0);
      }
      p.buy(gold);
      final coins = p.coins;
      p.signOut();
      expect(p.coins, 0);
      expect(p.owns(gold.id), isFalse);
      await p.useStore(store);
      expect(p.coins, coins);
      expect(p.owns(gold.id), isTrue);
      expect(p.equipped(ShopKind.frame), gold);

      final old = MemoryProgressStore();
      await old.save({'xp': 120});
      final q = LearnerProgress();
      await q.useStore(old);
      expect(q.coins, 120);
    },
  );

  test('level titles grow with the level', () {
    expect(levelTitle(1), 'มือใหม่');
    expect(levelTitle(3), 'นักสร้างบอท');
    expect(levelTitle(5), 'ช่างบอท');
    expect(levelTitle(8), 'ผู้เชี่ยวชาญ');
    expect(levelTitle(15), 'ปรมาจารย์บอท');
  });

  test('secret badges: night owl, early bird and flawless five', () {
    String? unlocked(DateTime now) {
      final p = LearnerProgress(clock: () => now);
      p.completeLesson(pythonCourse, pythonCourse.lessons[0], mistakes: 1);
      return p.unlockedAchievements
          .where((a) => a.hidden)
          .map((a) => a.id)
          .join(',');
    }

    expect(unlocked(DateTime(2026, 12, 9, 2)), 'night-owl');
    expect(unlocked(DateTime(2026, 12, 9, 6)), 'early-bird');
    expect(unlocked(DateTime(2026, 12, 9, 14)), '');
    final p = LearnerProgress(clock: () => DateTime(2026, 12, 9, 14));
    for (final lesson in pythonCourse.lessons.take(5)) {
      p.completeLesson(pythonCourse, lesson, mistakes: 0);
    }
    expect(p.unlockedAchievements.map((a) => a.id), contains('perfect-5'));
  });
}
