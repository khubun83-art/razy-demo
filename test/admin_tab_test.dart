import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/pages/app_shell.dart';
import 'package:razybot/state/progress.dart';

void main() {
  for (final admin in [false, true]) {
    testWidgets('the Discord tab shows only to admins: $admin', (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProgressScope(
          progress: LearnerProgress(),
          child: MaterialApp(home: AppShell(adminCheck: () async => admin)),
        ),
      );
      await tester.pump();
      expect(find.text('แอดมิน'), admin ? findsOneWidget : findsNothing);
      if (!admin) return;
      await tester.tap(find.text('แอดมิน'));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('ดูแล Discord'));
      await tester.pumpAndSettle();
      expect(find.text('สร้างเทมเพลตรวม'), findsOneWidget);
    });
  }
}
