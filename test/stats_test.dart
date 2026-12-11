import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/admin_stats.dart';
import 'package:razybot/data/courses.dart';
import 'package:razybot/pages/admin_page.dart';
import 'package:razybot/widgets/bar_chart.dart';
import 'package:razybot/pages/profile_page.dart';
import 'package:razybot/pages/survey_page.dart';
import 'package:razybot/state/progress.dart';

void main() {
  test('a learner is summed up without personal details', () {
    final p = LearnerProgress(clock: () => DateTime(2026, 12, 9, 10));
    p.completeLesson(pythonCourse, pythonCourse.lessons[0], mistakes: 0);
    expect(statsFrom(p.toJson()), {
      'xp': 15,
      'lessons': 1,
      'streak': 1,
      'day': '2026-12-09',
      'courses': {'python': 1},
    });
  });

  test('the admin summary adds up learners and answers', () {
    final stats = AdminStats.from(
      [
        {
          'xp': 100,
          'lessons': 4,
          'day': '2026-12-09',
          'courses': {'python': 4},
        },
        {
          'xp': 50,
          'lessons': 2,
          'day': '2026-12-01',
          'courses': {'python': 1, 'javascript': 1},
        },
      ],
      [
        {'rating': 5, 'comment': 'สนุก', 'at': '2026-12-02'},
        {'rating': 3, 'comment': '', 'at': '2026-12-03'},
        {'rating': 4, 'comment': 'ดี', 'at': '2026-12-09'},
      ],
      DateTime(2026, 12, 9),
    );
    expect(stats.learners, 2);
    expect(stats.totalXp, 150);
    expect(stats.averageXp, 75);
    expect(stats.lessons, 6);
    expect(stats.activeToday, 1);
    expect(stats.byCourse, {'python': 5, 'javascript': 1});
    expect(stats.answers, 3);
    expect(stats.averageRating, closeTo(4, .001));
    expect(stats.ratingCounts, [0, 0, 1, 1, 1]);
    // Only written comments, newest first.
    expect(stats.comments.map((c) => c.text), ['ดี', 'สนุก']);
  });

  test('no answers means no average', () {
    final stats = AdminStats.from([], [], DateTime(2026, 12, 9));
    expect(stats.averageRating, isNull);
    expect(stats.averageXp, 0);
  });

  testWidgets('the admin page shows the numbers', (tester) async {
    tester.view.physicalSize = const Size(360, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: AdminPage(
          load: () async => AdminStats.from(
            [
              {
                'xp': 120,
                'lessons': 3,
                'day': '2026-12-09',
                'courses': {'python': 3},
              },
            ],
            [
              {'rating': 5, 'comment': 'เยี่ยม', 'at': '2026-12-09'},
            ],
            DateTime(2026, 12, 9),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ผู้เรียนทั้งหมด'), findsOneWidget);
    expect(find.text('120'), findsWidgets);
    expect(find.text('5.0'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('เยี่ยม'), 200);
    expect(find.text('เยี่ยม'), findsOneWidget);
  });

  testWidgets('the admin page explains a refused read', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AdminPage(load: () async => throw Exception('permission-denied')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('อ่านสถิติไม่ได้'), findsOneWidget);
  });

  testWidgets('the survey needs a rating, then sends it', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final sent = <(int, String, String)>[];
    await tester.pumpWidget(
      MaterialApp(
        home: SurveyPage(
          submit: (rating, kind, comment) async =>
              sent.add((rating, kind, comment)),
        ),
      ),
    );
    await tester.tap(find.text('ส่งความเห็น'));
    await tester.pumpAndSettle();
    expect(sent, isEmpty);
    expect(find.textContaining('เลือกดาว'), findsOneWidget);

    await tester.tap(find.byTooltip('4 ดาว'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'แจ้งบั๊ก'));
    await tester.enterText(find.byType(TextField), 'ใช้ง่าย');
    await tester.tap(find.text('ส่งความเห็น'));
    await tester.pumpAndSettle();
    expect(sent, [(4, 'bug', 'ใช้ง่าย')]);
    expect(find.textContaining('ขอบคุณ'), findsOneWidget);
  });

  test('hiding from the ranking is remembered', () async {
    final store = MemoryProgressStore();
    final p = LearnerProgress();
    await p.useStore(store);
    expect(p.showInRanking, isTrue);
    p.setShowInRanking(false);
    expect(p.toJson()['showInRanking'], false);
    p.signOut();
    expect(p.showInRanking, isTrue);
    await p.useStore(store);
    expect(p.showInRanking, isFalse);
  });

  testWidgets('the profile has a switch for the ranking', (tester) async {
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
    await tester.scrollUntilVisible(find.text('แสดงชื่อฉันในอันดับ'), 200);
    await tester.ensureVisible(find.text('แสดงชื่อฉันในอันดับ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('แสดงชื่อฉันในอันดับ'));
    await tester.pumpAndSettle();
    expect(progress.showInRanking, isFalse);
  });
  test('answers are counted by kind and learners by XP', () {
    final stats = AdminStats.from(
      [
        {
          'xp': 10,
          'lessons': 1,
          'courses': {'python': 1},
        },
        {
          'xp': 60,
          'lessons': 1,
          'courses': {'python': 1},
        },
        {
          'xp': 150,
          'lessons': 1,
          'courses': {'python': 1},
        },
        {
          'xp': 300,
          'lessons': 1,
          'courses': {'python': 1},
        },
        {
          'xp': 900,
          'lessons': 1,
          'courses': {'python': 1},
        },
        {
          'xp': 99,
          'lessons': 1,
          'courses': {'python': 1},
        },
      ],
      [
        {'rating': 2, 'comment': 'แอปค้าง', 'kind': 'bug', 'at': '2026-12-09'},
        {
          'rating': 5,
          'comment': 'เพิ่มด่าน',
          'kind': 'suggestion',
          'at': '2026-12-08',
        },
        {'rating': 4, 'comment': 'ชอบมาก', 'at': '2026-12-07'},
      ],
      DateTime(2026, 12, 9),
    );
    expect(stats.xpBuckets, [1, 2, 1, 1, 1]);
    expect(stats.kindCounts, {
      'suggestion': 1,
      'bug': 1,
      'praise': 0,
      'other': 1,
    });
    expect(stats.comments.first.kind, 'bug');
    expect(stats.comments.last.kind, 'other');
  });

  testWidgets('a bar chart labels every bar', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BarChart(
            labels: ['ก', 'ข', 'ค'],
            values: [3, 0, 6],
            unit: 'คน',
          ),
        ),
      ),
    );
    expect(find.text('ก'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.byTooltip('ค: 6 คน'), findsOneWidget);
    expect(find.byTooltip('ข: 0 คน'), findsOneWidget);
  });

  testWidgets('the admin page filters comments by kind', (tester) async {
    tester.view.physicalSize = const Size(360, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: AdminPage(
          load: () async => AdminStats.from([], [
            {
              'rating': 2,
              'comment': 'แอปค้าง',
              'kind': 'bug',
              'at': '2026-12-09',
            },
            {
              'rating': 5,
              'comment': 'เพิ่มด่านเยอะ ๆ',
              'kind': 'suggestion',
              'at': '2026-12-08',
            },
          ], DateTime(2026, 12, 9)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('แอปค้าง'), 200);
    expect(find.text('เพิ่มด่านเยอะ ๆ'), findsOneWidget);

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'แจ้งบั๊ก'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'แจ้งบั๊ก'));
    await tester.pumpAndSettle();
    expect(find.text('แอปค้าง'), findsOneWidget);
    expect(find.text('เพิ่มด่านเยอะ ๆ'), findsNothing);
  });
}
