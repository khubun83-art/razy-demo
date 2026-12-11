import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/pages/blocks_page.dart';
import 'package:razybot/pages/create_page.dart';
import 'package:razybot/pages/run_page.dart';
import 'package:razybot/pages/templates_page.dart';
import 'package:razybot/pages/home_page.dart';
import 'package:razybot/pages/leaderboard_page.dart';
import 'package:razybot/pages/lessons_page.dart';
import 'package:razybot/pages/profile_page.dart';
import 'package:razybot/pages/register_page.dart';
import 'package:razybot/pages/rewards_page.dart';
import 'package:razybot/pages/shop_page.dart';
import 'package:razybot/state/progress.dart';

void main() {
  // English words are longer than Thai: nothing may overflow a small phone.
  final pages = <String, (Widget, String)>{
    'blocks': (const BlocksPage(blocks: []), 'Add an event'),
    'code': (const RunPage(), 'Run bot'),
    'templates': (const TemplatesPage(), 'Help bot'),
    'ranking': (
      LeaderboardPage(
        load: () async => const [Rank('a', 'Ann', 120)],
        myId: 'x',
      ),
      'You are not in the top 50 yet',
    ),
    'register': (
      RegisterPage(firebaseReady: Future.value()),
      'Create an account',
    ),
    'home': (const HomePage(), 'Make a bot'),
    'lessons': (const LessonsPage(), 'Chapter 0: meet discord.py'),
    'create': (const CreatePage(), 'Block builder'),
    'rewards': (const RewardsPage(), 'Achievements'),
    'profile': (const ProfilePage(), 'Day streak'),
    'shop': (const ShopPage(), 'Shop'),
  };
  test('the language picked on the phone beats the account', () async {
    final store = MemoryProgressStore();
    await store.save({'language': 'en'});
    final progress = LearnerProgress()..setLanguage('th');
    await progress.useStore(store);
    expect(progress.language, 'th');
    progress.signOut();
    expect(progress.language, 'th');
  });

  for (final MapEntry(key: name, value: (page, word)) in pages.entries) {
    testWidgets('$name fits a small phone in English', (tester) async {
      tester.view.physicalSize = const Size(360, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProgressScope(
          progress: LearnerProgress()..setLanguage('en'),
          child: MaterialApp(home: Scaffold(body: page)),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(word), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
