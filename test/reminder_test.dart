import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/courses.dart';
import 'package:razybot/pages/profile_page.dart';
import 'package:razybot/state/progress.dart';
import 'package:razybot/state/reminders.dart' as r;

class _Fake implements r.Reminders {
  final calls = <String>[];
  bool allow = true;

  @override
  Future<bool> requestPermission() async {
    calls.add('ask');
    return allow;
  }

  @override
  Future<void> schedule(
    DateTime first, {
    required String title,
    required String body,
  }) async => calls.add('schedule ${first.toIso8601String()}');

  @override
  Future<void> cancel() async => calls.add('cancel');
}

void main() {
  final today10 = DateTime(2026, 12, 9, 10);

  test('the next reminder is today if the time has not passed', () {
    expect(
      r.nextReminder(today10, 19 * 60, studiedToday: false),
      DateTime(2026, 12, 9, 19),
    );
  });

  test('after the time, or at the time, it is tomorrow', () {
    expect(
      r.nextReminder(DateTime(2026, 12, 9, 20), 19 * 60, studiedToday: false),
      DateTime(2026, 12, 10, 19),
    );
    expect(
      r.nextReminder(DateTime(2026, 12, 9, 19), 19 * 60, studiedToday: false),
      DateTime(2026, 12, 10, 19),
    );
  });

  test('someone who already studied today is not nagged today', () {
    expect(
      r.nextReminder(today10, 19 * 60, studiedToday: true),
      DateTime(2026, 12, 10, 19),
    );
  });

  test('month and year ends roll over', () {
    expect(
      r.nextReminder(DateTime(2026, 12, 31, 20), 19 * 60, studiedToday: false),
      DateTime(2027, 1, 1, 19),
    );
  });

  test('the setting is saved and starts off at 19:00', () async {
    final store = MemoryProgressStore();
    final p = LearnerProgress();
    await p.useStore(store);
    expect(p.reminderOn, isFalse);
    expect(p.reminderMinutes, 19 * 60);
    p.setReminder(on: true, minutes: 8 * 60 + 30);
    p.signOut();
    expect(p.reminderOn, isFalse);
    await p.useStore(store);
    expect(p.reminderOn, isTrue);
    expect(p.reminderMinutes, 510);
  });

  test(
    'turning it on schedules, studying moves it to tomorrow, off cancels',
    () {
      var now = today10;
      final p = LearnerProgress(clock: () => now);
      final fake = _Fake();
      final sync = r.ReminderSync(p, fake, clock: () => now)..start();
      addTearDown(sync.dispose);

      p.setReminder(on: true);
      expect(
        fake.calls.last,
        'schedule ${DateTime(2026, 12, 9, 19).toIso8601String()}',
      );

      p.completeLesson(pythonCourse, pythonCourse.lessons[0], mistakes: 1);
      expect(
        fake.calls.last,
        'schedule ${DateTime(2026, 12, 10, 19).toIso8601String()}',
      );

      final count = fake.calls.length;
      p.setThemeMode(ThemeMode.dark); // unrelated change
      expect(fake.calls.length, count);

      p.setReminder(minutes: 20 * 60);
      expect(
        fake.calls.last,
        'schedule ${DateTime(2026, 12, 10, 20).toIso8601String()}',
      );

      p.setReminder(on: false);
      expect(fake.calls.last, 'cancel');
    },
  );

  testWidgets('the profile switch asks permission first', (tester) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fake = _Fake()..allow = false;
    r.reminders = fake;
    final progress = LearnerProgress();
    await tester.pumpWidget(
      ProgressScope(
        progress: progress,
        child: const MaterialApp(home: Scaffold(body: ProfilePage())),
      ),
    );
    await tester.scrollUntilVisible(find.text('เตือนให้เรียนทุกวัน'), 200);
    await tester.ensureVisible(find.text('เตือนให้เรียนทุกวัน'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('เตือนให้เรียนทุกวัน'));
    await tester.pumpAndSettle();
    expect(progress.reminderOn, isFalse);
    expect(find.textContaining('ไม่ได้รับอนุญาต'), findsOneWidget);

    fake.allow = true;
    await tester.tap(find.text('เตือนให้เรียนทุกวัน'));
    await tester.pumpAndSettle();
    expect(progress.reminderOn, isTrue);
    expect(find.text('เวลา 19:00'), findsOneWidget);
  });
}
