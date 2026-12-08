import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/courses.dart';
import 'package:flutter_application_1/data/guides.dart';
import 'package:flutter_application_1/pages/app_shell.dart';
import 'package:flutter_application_1/state/progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('signing out keeps the saved progress', () async {
    final store = MemoryProgressStore();
    final progress = LearnerProgress();
    await progress.useStore(store);
    progress.place('python', 2);

    progress.signOut();
    expect(progress.placed, isFalse);

    await progress.useStore(store);
    expect(progress.startAt('python'), 2);
  });

  test('lessons unlock in order and award XP once in full', () {
    final p = LearnerProgress();
    final c = pythonCourse;
    expect(p.isUnlocked(c, 1), isFalse);

    final first = p.completeLesson(c, c.lessons[0], mistakes: 0);
    expect(first.xpEarned, 15);
    expect(p.isUnlocked(c, 1), isTrue);

    final again = p.completeLesson(c, c.lessons[0], mistakes: 1);
    expect(again.xpEarned, 5);
    expect(p.totalCompleted, 1);
  });

  test('streak grows on consecutive days and resets after a gap', () {
    var now = DateTime(2026, 1, 1, 20);
    final p = LearnerProgress(clock: () => now);
    void study() =>
        p.completeLesson(pythonCourse, pythonCourse.lessons[0], mistakes: 0);

    study();
    study();
    expect(p.streak, 1);
    now = DateTime(2026, 1, 2, 8);
    study();
    expect(p.streak, 2);
    now = DateTime(2026, 1, 5);
    expect(p.streak, 0);
    study();
    expect(p.streak, 1);
  });

  test('progress survives a save and load', () async {
    final store = MemoryProgressStore();
    final p = LearnerProgress(store: store);
    p.completeLesson(
      javascriptCourse,
      javascriptCourse.lessons[0],
      mistakes: 0,
    );
    p.loseHeart();

    final restored = LearnerProgress(store: store);
    await restored.load();
    expect(restored.toJson(), p.toJson());
  });

  test('every exercise has a valid answer', () {
    for (final course in courses) {
      for (final lesson in course.lessons) {
        for (final e in lesson.exercises) {
          switch (e) {
            case ChoiceExercise():
              expect(e.answer, inInclusiveRange(0, e.options.length - 1));
            case FillExercise():
              expect(e.options, contains(e.answer));
              expect(e.code, contains('____'));
            case ArrangeExercise():
              expect(e.lines.length, greaterThan(1));
          }
        }
      }
    }
  });

  test('every lesson has a document', () {
    for (final course in courses) {
      for (final lesson in course.lessons) {
        expect(guides[lesson.id], isNotEmpty, reason: lesson.id);
      }
    }
  });

  testWidgets('finishing a lesson on a small phone updates XP', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final progress = LearnerProgress();
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            ProgressScope(progress: progress, child: child!),
        home: const AppShell(),
      ),
    );

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    final lesson = pythonCourse.lessons.first;
    await tap(find.byKey(ValueKey('lesson-${lesson.id}')).first);
    while (find.text('เริ่มทำแบบฝึก').evaluate().isEmpty) {
      await tap(find.text('ต่อไป'));
    }
    await tap(find.text('เริ่มทำแบบฝึก'));

    for (final e in lesson.exercises) {
      switch (e) {
        case ChoiceExercise():
          await tap(find.text(e.options[e.answer]));
        case FillExercise():
          await tap(find.text(e.answer));
        case ArrangeExercise():
          for (final line in e.lines) {
            await tap(find.text(line));
          }
      }
      await tap(find.text('ตรวจคำตอบ'));
      await tap(find.text('ต่อไป'));
    }

    expect(find.text('จบบทเรียนแล้ว!'), findsOneWidget);
    expect(progress.xp, 15);
    await tap(find.text('กลับไปเส้นทางเรียน'));

    for (final tab in ['บทเรียน', 'สร้างบอท', 'รางวัล', 'โปรไฟล์']) {
      await tap(find.text(tab).last);
      expect(tester.takeException(), isNull);
    }
  });
}
