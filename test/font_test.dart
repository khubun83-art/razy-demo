import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/app_fonts.dart';
import 'package:razybot/pages/profile_page.dart';
import 'package:razybot/state/progress.dart';

void main() {
  test('unknown ids fall back to the default look', () {
    expect(appFontById('nope').id, 'mix');
    expect(appFontById('kanit').body, 'Kanit');
  });

  test('the font choice is saved and cleared on sign-out', () async {
    final store = MemoryProgressStore();
    final p = LearnerProgress();
    await p.useStore(store);
    p.setFont('prompt');
    p.signOut();
    expect(p.font, 'mix');
    await p.useStore(store);
    expect(p.font, 'prompt');
  });

  testWidgets('the profile lets you pick a font', (tester) async {
    tester.view.physicalSize = const Size(400, 2800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final p = LearnerProgress();
    await tester.pumpWidget(
      ProgressScope(
        progress: p,
        child: const MaterialApp(home: Scaffold(body: ProfilePage())),
      ),
    );
    await tester.tap(find.textContaining('รูปแบบตัวอักษร'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('font-kanit')));
    await tester.pumpAndSettle();
    expect(p.font, 'kanit');
    expect(find.textContaining('Kanit'), findsOneWidget);
  });
}
