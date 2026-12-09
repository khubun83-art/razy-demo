import 'package:flutter/material.dart';
import 'package:razybot/pages/change_password_page.dart';
import 'package:razybot/pages/profile_page.dart';
import 'package:razybot/state/progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('password change checks the rules before saving', (tester) async {
    final calls = <(String, String)>[];
    await tester.pumpWidget(
      MaterialApp(
        home: ChangePasswordPage(
          onChange: (current, next) async => calls.add((current, next)),
        ),
      ),
    );
    Future<void> fill(String next, String confirm) async {
      await tester.enterText(find.byType(TextFormField).at(0), 'OldPass123');
      await tester.enterText(find.byType(TextFormField).at(1), next);
      await tester.enterText(find.byType(TextFormField).at(2), confirm);
      await tester.tap(find.text('บันทึกรหัสผ่านใหม่'));
      await tester.pumpAndSettle();
    }

    await fill('short', 'short');
    await fill('NewPass123', 'Different123');
    expect(calls, isEmpty);

    await fill('NewPass123', 'NewPass123');
    expect(calls, [('OldPass123', 'NewPass123')]);
  });

  testWidgets('theme choice is kept in progress', (tester) async {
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
    await tester.scrollUntilVisible(find.text('มืด'), 200);
    await tester.ensureVisible(find.text('มืด'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('มืด'));
    await tester.pumpAndSettle();

    expect(progress.themeMode, ThemeMode.dark);
    expect(progress.toJson()['theme'], 'dark');
    expect(tester.takeException(), isNull);
  });
}
