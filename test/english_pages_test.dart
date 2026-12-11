import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/pages/create_page.dart';
import 'package:razybot/pages/home_page.dart';
import 'package:razybot/pages/lessons_page.dart';
import 'package:razybot/pages/profile_page.dart';
import 'package:razybot/pages/rewards_page.dart';
import 'package:razybot/pages/shop_page.dart';
import 'package:razybot/state/progress.dart';

void main() {
  // English words are longer than Thai: nothing may overflow a small phone.
  const pages = <String, (Widget, String)>{
    'home': (HomePage(), 'Make a bot'),
    'lessons': (LessonsPage(), 'Chapter 0: meet discord.py'),
    'create': (CreatePage(), 'Block builder'),
    'rewards': (RewardsPage(), 'Achievements'),
    'profile': (ProfilePage(), 'Day streak'),
    'shop': (ShopPage(), 'Shop'),
  };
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
