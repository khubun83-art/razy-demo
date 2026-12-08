import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/courses.dart';
import 'package:flutter_application_1/pages/placement_page.dart';
import 'package:flutter_application_1/state/progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('starts at the first lesson the learner gets wrong', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final progress = LearnerProgress();
    var done = false;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            ProgressScope(progress: progress, child: child!),
        home: PlacementPage(onDone: () => done = true),
      ),
    );

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Python'));
    await tap(find.text('รู้พื้นฐานภาษา'));
    // Right on lesson 1, then give up on lesson 2.
    await tap(find.text('Hello Bot'));
    await tap(find.text('ตอบ'));
    await tap(find.text('ไม่รู้ เริ่มเรียนจากตรงนี้'));

    expect(done, isTrue);
    expect(progress.nextLessonIndex(pythonCourse), 1);
    expect(progress.isUnlocked(pythonCourse, 1), isTrue);
    expect(progress.isUnlocked(pythonCourse, 2), isFalse);
    // Skipping earns nothing.
    expect(progress.xp, 0);
    expect(progress.totalCompleted, 0);
  });
}
