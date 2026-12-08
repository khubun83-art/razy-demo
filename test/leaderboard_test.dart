import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/leaderboard_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> open(
    WidgetTester tester,
    Future<List<Rank>> Function() load,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: LeaderboardPage(load: load, myId: 'b'),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('ranks learners and marks me', (tester) async {
    await open(
      tester,
      () async => const [
        Rank('a', 'Ann', 250),
        Rank('b', 'ชื่อยาวมาก ๆ ๆ ๆ ๆ ๆ ๆ ๆ ๆ', 90),
      ],
    );
    expect(find.text('Ann'), findsOneWidget);
    expect(find.text('เลเวล 3'), findsOneWidget);
    expect(find.text('250 XP'), findsOneWidget);
    expect(find.text('เลเวล 1 • คุณ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('says when the ranking cannot load', (tester) async {
    await open(tester, () async => throw Exception('permission-denied'));
    expect(find.textContaining('โหลดอันดับไม่ได้'), findsOneWidget);
  });
}
