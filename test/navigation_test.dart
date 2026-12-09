import 'package:flutter/material.dart';
import 'package:razybot/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('no back arrow after sign-in, and sign-out returns to welcome', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MyApp(firebaseReady: Future<void>.value()));
    // The loading page animates forever, so pump fixed steps.
    Future<void> settle() async {
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await settle();
      await tester.tap(finder);
      await settle();
    }

    await tap(find.text('เริ่มเลย'));
    await tester.enterText(find.byType(TextFormField).at(0), 'learner');
    await tester.enterText(find.byType(TextFormField).at(1), 'BotStudy1');
    await tap(find.text('เข้าสู่ระบบ'));
    await tap(find.text('Python'));
    await tap(find.text('เพิ่งเริ่มต้น'));
    await tap(find.text('ข้าม'));
    await tap(find.text('บทเรียน').last);
    expect(find.byType(BackButton), findsNothing);

    await tap(find.text('โปรไฟล์').last);
    await tap(find.text('ออกจากระบบ'));
    expect(find.text('เริ่มเลย'), findsOneWidget);
  });
}
