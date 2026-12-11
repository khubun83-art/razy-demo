import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/courses.dart';
import 'package:razybot/pages/about_page.dart';
import 'package:razybot/pages/api_page.dart';
import 'package:razybot/pages/blocks_page.dart';
import 'package:razybot/pages/bot_lab_page.dart';
import 'package:razybot/pages/certificate_page.dart';
import 'package:razybot/pages/challenges_page.dart';
import 'package:razybot/pages/combine_page.dart';
import 'package:razybot/pages/create_page.dart';
import 'package:razybot/pages/dev_code_page.dart';
import 'package:razybot/pages/dev_portal_page.dart';
import 'package:razybot/pages/discord_admin_page.dart';
import 'package:razybot/pages/docs_page.dart';
import 'package:razybot/pages/home_page.dart';
import 'package:razybot/pages/leaderboard_page.dart';
import 'package:razybot/pages/lesson_page.dart';
import 'package:razybot/pages/lessons_page.dart';
import 'package:razybot/pages/login_page.dart';
import 'package:razybot/pages/onboarding_page.dart';
import 'package:razybot/pages/placement_page.dart';
import 'package:razybot/pages/profile_page.dart';
import 'package:razybot/pages/register_page.dart';
import 'package:razybot/pages/rewards_page.dart';
import 'package:razybot/pages/run_page.dart';
import 'package:razybot/pages/server_setup_page.dart';
import 'package:razybot/pages/shop_page.dart';
import 'package:razybot/pages/templates_page.dart';
import 'package:razybot/pages/terms_page.dart';
import 'package:razybot/pages/token_page.dart';
import 'package:razybot/data/support_server.dart';
import 'package:razybot/state/progress.dart';

void main() {
  final pages = <String, Widget Function()>{
    'about': () => const AboutPage(),
    'api': () => const ApiPage(),
    'blocks': () => BlocksPage(blocks: supportBlocks()),
    'botLab': () => BotLabPage(blocks: supportBlocks()),
    'certificate': () => CertificatePage(
      course: pythonCourse,
      name: 'ชื่อที่ยาวมากเป็นพิเศษสำหรับทดสอบ การล้นของจอ',
    ),
    'challenges': () => const ChallengesPage(),
    'combine': () => const CombinePage(admin: true),
    'create': () => const CreatePage(),
    'devCode': () => DevCodePage(onSend: (a, b) async {}),
    'devPortal': () => const DevPortalPage(),
    'admin': () => const DiscordAdminPage(),
    'docs': () => const DocsPage(),
    'home': () => const HomePage(),
    'ranking': () => LeaderboardPage(
      load: () async => const [Rank('a', 'ชื่อยาวมาก ๆ ๆ ๆ ๆ ๆ ๆ ๆ', 99999)],
      myId: 'a',
    ),
    'lesson': () =>
        LessonPage(course: pythonCourse, lesson: pythonCourse.lessons.first),
    'lessons': () => const LessonsPage(),
    'login': () => LoginPage(firebaseReady: Future.value()),
    'onboarding': () => OnboardingPage(onDone: () {}),
    'placement': () => PlacementPage(onDone: () {}),
    'profile': () => const ProfilePage(),
    'register': () => RegisterPage(firebaseReady: Future.value()),
    'rewards': () => const RewardsPage(),
    'run': () => const RunPage(),
    'setup': () => const ServerSetupPage(),
    'care': () => const ServerSetupPage(care: true),
    'supportPreset': () => const ServerSetupPage(preset: supportSetup),
    'shop': () => const ShopPage(),
    'templates': () => const TemplatesPage(),
    'terms': () => const TermsPage(developer: true),
    'token': () => const TokenPage(),
  };

  for (final language in ['th', 'en']) {
    for (final MapEntry(key: name, value: page) in pages.entries) {
      // A small phone with large text, the usual way a layout breaks.
      testWidgets('$name holds up: $language', (tester) async {
        tester.view.physicalSize = const Size(320, 620);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProgressScope(
            progress: LearnerProgress()..setLanguage(language),
            child: MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(1.4)),
                child: child!,
              ),
              home: Scaffold(body: page()),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        // Scroll to the end: rows further down are only built then.
        final scrollable = find.byType(Scrollable);
        if (scrollable.evaluate().isNotEmpty) {
          for (var i = 0; i < 12; i++) {
            await tester.drag(
              scrollable.first,
              const Offset(0, -450),
              warnIfMissed: false,
            );
            await tester.pump(const Duration(milliseconds: 100));
            expect(tester.takeException(), isNull);
          }
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 6));
      });
    }
  }

  test('a damaged save never stops the app from opening', () async {
    const junk = [
      null,
      'x',
      7,
      true,
      <Object>[],
      <String, Object>{},
      [1, 'a'],
    ];
    final keys = (LearnerProgress()..claimWelcome()).toJson().keys.toList()
      ..addAll(['draft', 'photo', 'heartsAt', 'lastStudyDay', 'startAt']);
    final broken = <String>[];
    for (final key in keys) {
      for (final value in junk) {
        final store = MemoryProgressStore();
        await store.save({key: value});
        try {
          final progress = LearnerProgress(store: store);
          await progress.load();
          progress.hearts;
          progress.streak;
          progress.projectNames;
          progress.draft;
          progress.loseHeart();
        } catch (error) {
          broken.add('$key = $value: ${error.runtimeType}');
          break;
        }
      }
    }
    expect(broken, isEmpty);
  });
}
