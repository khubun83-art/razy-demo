import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/pages/onboarding_page.dart';
import 'package:razybot/state/progress.dart';

void main() {
  Future<(LearnerProgress, List<int>)> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final progress = LearnerProgress();
    final done = <int>[];
    await tester.pumpWidget(
      ProgressScope(
        progress: progress,
        child: MaterialApp(home: OnboardingPage(onDone: () => done.add(1))),
      ),
    );
    return (progress, done);
  }

  testWidgets('four steps, the third explains the Discord setup', (
    tester,
  ) async {
    final (progress, done) = await open(tester);
    expect(find.text('เรียนทีละนิด'), findsOneWidget);
    await tester.tap(find.text('ถัดไป'));
    await tester.pumpAndSettle();
    expect(find.text('ต่อบล็อก ได้โค้ด'), findsOneWidget);
    await tester.tap(find.text('ถัดไป'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Message Content Intent'), findsOneWidget);
    expect(find.textContaining('Token'), findsWidgets);
    expect(progress.onboarded, isFalse);
    await tester.tap(find.text('ถัดไป'));
    await tester.pumpAndSettle();
    expect(find.text('สะสมรางวัล'), findsOneWidget);
    await tester.tap(find.text('เริ่มเลย'));
    await tester.pumpAndSettle();
    expect(done, [1]);
    expect(progress.onboarded, isTrue);
    expect(progress.toJson()['onboarded'], true);
  });

  testWidgets('skipping counts as done', (tester) async {
    final (progress, done) = await open(tester);
    await tester.tap(find.text('ข้าม'));
    await tester.pumpAndSettle();
    expect(done, [1]);
    expect(progress.onboarded, isTrue);
  });

  test('the flag is saved and cleared with the learner', () async {
    final store = MemoryProgressStore();
    final p = LearnerProgress();
    await p.useStore(store);
    p.setOnboarded();
    p.signOut();
    expect(p.onboarded, isFalse);
    await p.useStore(store);
    expect(p.onboarded, isTrue);
  });
}
