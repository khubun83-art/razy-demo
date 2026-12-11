import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/server_setup.dart';
import 'package:razybot/pages/server_setup_page.dart';
import 'package:razybot/state/progress.dart';

void main() {
  test('settings survive saving and are limited', () {
    const setup = ServerSetup(
      roles: [
        RoleRule('a', questions: ['1', '2'], keys: ['h']),
      ],
      ticket: true,
      clearPinned: true,
    );
    final back = ServerSetup.decode(setup.encode());
    expect(back.roles.single.keys, ['h']);
    expect(back.ticket, isTrue);
    expect(back.clearPinned, isTrue);
    final many = ServerSetup(
      roles: [
        RoleRule('a', questions: List.filled(9, 'x'), keys: const ['h']),
      ],
    );
    expect(ServerSetup.decode(many.encode()).roles.single.questions.length, 4);
    expect(setup.python().join('\n'), contains('name="getrole"'));
    expect(
      const ServerSetup(clear: false).python().join('\n'),
      isNot(contains('name="clear"')),
    );
  });

  testWidgets('a role card gets its own questions', (tester) async {
    tester.view.physicalSize = const Size(400, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProgressScope(
        progress: LearnerProgress(),
        child: const MaterialApp(home: ServerSetupPage()),
      ),
    );
    await tester.tap(find.text('เพิ่มคำถาม'));
    await tester.pump();
    expect(find.text('คำถามของฉัน'), findsOneWidget);
    await tester.tap(find.text('เพิ่มยศ'));
    await tester.pump();
    expect(find.text('ถามชื่อ'), findsNWidgets(2));
    await tester.tap(find.byTooltip('เอายศนี้ออก').first);
    await tester.pumpAndSettle();
    expect(find.text('ถามชื่อ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
