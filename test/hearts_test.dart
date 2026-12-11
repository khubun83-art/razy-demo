import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/state/progress.dart';

void main() {
  test('a heart comes back every 30 minutes', () async {
    var now = DateTime(2026, 12, 13, 8);
    final progress = LearnerProgress(clock: () => now);
    for (var i = 0; i < 7; i++) {
      progress.loseHeart();
    }
    expect(progress.hearts, 0);
    expect(progress.nextHeartIn, const Duration(minutes: 30));
    now = now.add(const Duration(minutes: 70));
    expect(progress.hearts, 2);
    expect(progress.nextHeartIn, const Duration(minutes: 20));
    progress.loseHeart();
    expect(progress.hearts, 1);
    expect(progress.nextHeartIn, const Duration(minutes: 20));
    now = now.add(const Duration(days: 1));
    expect(progress.hearts, 5);
    expect(progress.nextHeartIn, isNull);
  });

  test('XP buys a heart without lowering the level', () async {
    final store = MemoryProgressStore();
    await store.save({'xp': 130, 'hearts': 0});
    final progress = LearnerProgress(store: store);
    await progress.load();
    expect(progress.buyHeart(), isTrue);
    expect(progress.hearts, 1);
    expect(progress.spendableXp, 110);
    expect(progress.xp, 130);
    expect(progress.level, 2);
  });
}
