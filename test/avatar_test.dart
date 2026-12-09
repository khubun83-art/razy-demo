import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/avatars.dart';
import 'package:flutter_application_1/pages/leaderboard_page.dart';
import 'package:flutter_application_1/pages/profile_page.dart';
import 'package:flutter_application_1/state/progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the avatar is saved with progress and survives sign-in', () async {
    final store = MemoryProgressStore();
    final p = LearnerProgress();
    await p.useStore(store);
    expect(p.avatar, isNull);

    p.setAvatar('cat');
    expect(p.toJson()['avatar'], 'cat');

    p.signOut();
    expect(p.avatar, isNull);
    await p.useStore(store);
    expect(p.avatar, 'cat');
  });

  test('an unknown avatar id is ignored', () {
    expect(avatarEmoji('nope'), isNull);
    expect(avatarEmoji(null), isNull);
    expect(avatarEmoji('cat'), '🐱');
    expect(avatars.map((a) => a.id).toSet().length, avatars.length);
    expect(avatars.map((a) => a.id), containsAll(['cat', 'dog', 'chicken']));
  });

  testWidgets('pick an avatar from the profile', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final progress = LearnerProgress();
    await tester.pumpWidget(
      ProgressScope(
        progress: progress,
        child: const MaterialApp(home: Scaffold(body: ProfilePage())),
      ),
    );
    await tester.tap(find.byTooltip('เปลี่ยนรูปโปรไฟล์'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('🐔'));
    await tester.pumpAndSettle();

    expect(progress.avatar, 'chicken');
    // Shown in the header now, and the picker is closed.
    expect(find.text('🐔'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the ranking shows each learner avatar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LeaderboardPage(
          myId: 'x',
          load: () async => const [Rank('a', 'Ann', 50, 'dog')],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('🐶'), findsOneWidget);
  });
}
