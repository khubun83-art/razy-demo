import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/courses.dart';
import 'package:razybot/pages/lesson_page.dart';
import 'package:razybot/state/progress.dart';
import 'package:razybot/widgets/confetti.dart';

void main() {
  Finder paint() => find.descendant(
    of: find.byType(ConfettiBurst),
    matching: find.byType(CustomPaint),
  );

  testWidgets('confetti falls and then stops', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ConfettiBurst())),
    );
    expect(paint(), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    // Finished: nothing keeps animating.
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('no confetti when the phone asks for less motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(body: ConfettiBurst()),
        ),
      ),
    );
    expect(paint(), findsNothing);
  });

  testWidgets('the summary counts up the XP and lists the rewards', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: LessonSummary(
          result: LessonResult(
            xpEarned: 15,
            streak: 3,
            newAchievements: [],
            goalBonus: 10,
            streakRewards: [(3, 10)],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('+15 XP'), findsOneWidget);
    expect(find.textContaining('โบนัสเป้าหมายรายวัน +10 XP'), findsOneWidget);
    expect(
      find.textContaining('รางวัลเรียนต่อเนื่อง 3 วัน +10 XP'),
      findsOneWidget,
    );
    expect(find.byType(ConfettiBurst), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a right answer celebrates, a wrong one does not', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final lesson = pythonCourse.lessons.first;
    final first = lesson.exercises.first as ChoiceExercise;
    Future<void> answer(int option) async {
      await tester.pumpWidget(
        ProgressScope(
          progress: LearnerProgress(),
          child: MaterialApp(
            key: UniqueKey(),
            home: LessonPage(course: pythonCourse, lesson: lesson),
          ),
        ),
      );
      await tester.tap(find.text(first.options[option]));
      await tester.pump();
      await tester.tap(find.text('ตรวจคำตอบ'));
      await tester.pump(const Duration(milliseconds: 100));
    }

    await answer(first.answer);
    expect(find.byType(ConfettiBurst), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));

    await answer((first.answer + 1) % first.options.length);
    expect(find.byType(ConfettiBurst), findsNothing);
  });
}
