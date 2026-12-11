import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/server_setup.dart';
import 'package:razybot/pages/server_setup_page.dart';

void main() {
  test('settings survive saving and are limited', () {
    const setup = ServerSetup(
      roles: ['a'],
      questions: ['1', '2'],
      ticket: true,
    );
    final back = ServerSetup.decode(setup.encode());
    expect(back.roles, ['a']);
    expect(back.ticket, isTrue);
    final many = ServerSetup(questions: List.filled(9, 'x'));
    expect(ServerSetup.decode(many.encode()).questions, hasLength(5));
    expect(setup.python().join('\n'), contains('name="register"'));
    expect(
      const ServerSetup(clear: false).python().join('\n'),
      isNot(contains('name="clear"')),
    );
  });

  testWidgets('the plus button adds a question', (tester) async {
    tester.view.physicalSize = const Size(400, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: ServerSetupPage()));
    await tester.tap(find.text('เพิ่มคำถาม'));
    await tester.pump();
    expect(find.text('คำถามของฉัน 1'), findsOneWidget);
  });
}
