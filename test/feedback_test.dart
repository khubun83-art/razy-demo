import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/courses.dart';
import 'package:razybot/data/feedback_phrases.dart';
import 'package:razybot/pages/lesson_page.dart';
import 'package:razybot/pages/profile_page.dart';
import 'package:razybot/state/effects.dart';
import 'package:razybot/state/progress.dart';
import 'package:razybot/widgets/shake_box.dart';

class _FakeSfx implements Sfx {
  final played = <SoundEffect>[];

  @override
  Future<void> play(SoundEffect effect) async => played.add(effect);
}

void main() {
  test('sound and shaking are on by default and are remembered', () async {
    final store = MemoryProgressStore();
    final p = LearnerProgress();
    await p.useStore(store);
    expect(p.soundOn, isTrue);
    expect(p.vibrationOn, isTrue);
    p.setSound(false);
    p.setVibration(false);
    p.signOut();
    expect(p.soundOn, isTrue);
    await p.useStore(store);
    expect(p.soundOn, isFalse);
    expect(p.vibrationOn, isFalse);
  });

  test('phrases: right and wrong differ, and a streak is named', () {
    expect(correctPhrases, contains(feedbackPhrase(true, 0, 0)));
    expect(wrongPhrases, contains(feedbackPhrase(false, 0, 0)));
    expect(feedbackPhrase(true, 3, 4), contains('4'));
    expect(feedbackPhrase(true, 3, 4), contains('ติดกัน'));
    // Different attempts can give different words.
    expect(
      {for (var i = 0; i < 5; i++) feedbackPhrase(true, i, 0)}.length,
      greaterThan(1),
    );
  });

  testWidgets('the screen shakes when told to, then settles', (tester) async {
    Future<double> offset(int shakes, bool enabled) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ShakeBox(
            shakes: shakes,
            enabled: enabled,
            child: const Text('x'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 60));
      final transform = tester.widget<Transform>(
        find.descendant(
          of: find.byType(ShakeBox),
          matching: find.byType(Transform),
        ),
      );
      return transform.transform.getTranslation().x;
    }

    expect(await offset(0, true), 0);
    expect(await offset(1, true), isNot(0));
    await tester.pump(const Duration(seconds: 1));
    expect(
      tester
          .widget<Transform>(
            find.descendant(
              of: find.byType(ShakeBox),
              matching: find.byType(Transform),
            ),
          )
          .transform
          .getTranslation()
          .x,
      0,
    );
    // Off: a new shake does nothing.
    await tester.pumpWidget(const SizedBox());
    expect(await offset(0, false), 0);
    expect(await offset(1, false), 0);
  });

  group('in a lesson', () {
    late _FakeSfx fake;
    late int buzzes;

    setUp(() {
      fake = _FakeSfx();
      sfx = fake;
      buzzes = 0;
    });

    Future<LearnerProgress> answer(
      WidgetTester tester, {
      required bool right,
      bool sound = true,
      bool shake = true,
    }) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') buzzes++;
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final progress = LearnerProgress()
        ..setSound(sound)
        ..setVibration(shake);
      final lesson = pythonCourse.lessons.first;
      final first = lesson.exercises.first as ChoiceExercise;
      await tester.pumpWidget(
        ProgressScope(
          progress: progress,
          child: MaterialApp(
            home: LessonPage(course: pythonCourse, lesson: lesson),
          ),
        ),
      );
      final option = right
          ? first.answer
          : (first.answer + 1) % first.options.length;
      await tester.tap(find.text(first.options[option]));
      await tester.pump();
      await tester.tap(find.text('ตรวจคำตอบ'));
      await tester.pump(const Duration(milliseconds: 400));
      return progress;
    }

    testWidgets('a right answer: ding, robot, a praise, no buzz', (
      tester,
    ) async {
      await answer(tester, right: true);
      expect(fake.played, [SoundEffect.correct]);
      expect(buzzes, 0);
      expect(find.byKey(const ValueKey('feedback-robot')), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is Text && correctPhrases.contains(w.data),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a wrong answer: buzz sound, vibration, robot', (tester) async {
      await answer(tester, right: false);
      expect(fake.played, [SoundEffect.wrong]);
      expect(buzzes, 1);
      expect(find.byKey(const ValueKey('feedback-robot')), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is Text && wrongPhrases.contains(w.data),
        ),
        findsOneWidget,
      );
    });

    testWidgets('both can be turned off', (tester) async {
      await answer(tester, right: false, sound: false, shake: false);
      expect(fake.played, isEmpty);
      expect(buzzes, 0);
    });
  });

  testWidgets('the profile has switches for sound and shaking', (tester) async {
    tester.view.physicalSize = const Size(360, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final progress = LearnerProgress();
    await tester.pumpWidget(
      ProgressScope(
        progress: progress,
        child: const MaterialApp(home: Scaffold(body: ProfilePage())),
      ),
    );
    await tester.scrollUntilVisible(find.text('เสียงเอฟเฟกต์'), 200);
    await tester.ensureVisible(find.text('เสียงเอฟเฟกต์'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('เสียงเอฟเฟกต์'));
    await tester.pumpAndSettle();
    expect(progress.soundOn, isFalse);
    await tester.ensureVisible(find.text('สั่นเมื่อตอบผิด'));
    await tester.tap(find.text('สั่นเมื่อตอบผิด'));
    await tester.pumpAndSettle();
    expect(progress.vibrationOn, isFalse);
  });
}
