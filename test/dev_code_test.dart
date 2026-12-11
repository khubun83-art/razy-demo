import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/pages/dev_code_page.dart';

void main() {
  testWidgets('code with a token is not sent', (tester) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final sent = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: DevCodePage(onSend: (title, code) async => sent.add(code)),
      ),
    );
    await tester.enterText(find.byType(TextField).first, 'x');
    // Not a real token, only its shape.
    final fake = '${'a' * 24}.${'b' * 6}.${'c' * 30}';
    await tester.enterText(find.byType(TextField).last, 'client.run("$fake")');
    await tester.tap(find.text('ส่งตรวจ'));
    await tester.pump();
    expect(sent, isEmpty);
    await tester.enterText(find.byType(TextField).last, 'print(1)');
    await tester.tap(find.text('ส่งตรวจ'));
    await tester.pump();
    expect(sent, ['print(1)']);
  });
}
