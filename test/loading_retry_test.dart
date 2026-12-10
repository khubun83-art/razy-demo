import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/pages/app_loading_page.dart';
import 'package:razybot/pages/placement_page.dart';
import 'package:razybot/state/progress.dart';

void main() {
  Future<void> open(WidgetTester tester, Future<bool> Function() load) async {
    await tester.pumpWidget(
      ProgressScope(
        progress: LearnerProgress(),
        child: MaterialApp(home: AppLoadingPage(load: load)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump();
  }

  testWidgets('a failed load offers a retry instead of acting new', (
    tester,
  ) async {
    var calls = 0;
    await open(tester, () async => ++calls > 1);
    expect(find.text('โหลดความคืบหน้าไม่ได้'), findsOneWidget);
    expect(find.byType(PlacementPage), findsNothing);

    await tester.tap(find.text('ลองใหม่'));
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump(const Duration(seconds: 1));
    expect(calls, 2);
    expect(find.byType(PlacementPage), findsOneWidget);
  });

  testWidgets('the learner can still go on without saving', (tester) async {
    await open(tester, () async => false);
    await tester.tap(find.text('เข้าใช้โดยไม่บันทึก'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PlacementPage), findsOneWidget);
  });
}
