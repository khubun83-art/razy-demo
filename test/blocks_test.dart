import 'package:flutter/material.dart';
import 'package:razybot/data/blocks.dart';
import 'package:razybot/pages/builder_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('generates both languages from blocks', () {
    final blocks = [
      TriggerBlock(
        TriggerType.command,
        value: '!ping',
        actions: [ActionBlock(ActionType.send, 'say "hi"')],
      ),
    ];
    final py = generatePython(blocks);
    expect(py, contains('if message.content == "!ping":'));
    expect(py, contains(r'await message.channel.send("say \"hi\"")'));
    expect(py, contains('intents.message_content = True'));
    expect(py, isNot(contains('intents.members')));
    final js = generateJavaScript(blocks);
    expect(js, contains('message.content === "!ping"'));
    expect(js, contains('GatewayIntentBits.MessageContent'));
  });

  test('an empty keyword does not match every message', () {
    final blocks = [TriggerBlock(TriggerType.contains, value: '  ')];
    expect(generatePython(blocks), isNot(contains('on_message')));
    expect(generateJavaScript(blocks), isNot(contains('MessageCreate')));
  });

  testWidgets('connect a block and view the code', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BuilderPage(
            // A text command: slash commands have no message to react to.
            blocks: [TriggerBlock(TriggerType.command, value: '!ping')],
          ),
        ),
      ),
    );

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.text('ต่อบล็อก'));
    await tap(find.widgetWithText(ListTile, 'กดอีโมจิ'));
    await tap(find.text('ดูโค้ด'));
    expect(find.textContaining('add_reaction'), findsOneWidget);
    await tap(find.text('JavaScript'));
    expect(find.textContaining('message.react'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('drag a block from the palette onto the stack', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: BuilderPage())),
    );

    final from = tester.getCenter(find.text('ตอบกลับคนส่ง'));
    final to = tester.getCenter(find.text('ต่อบล็อก')) - const Offset(0, 30);
    final drag = await tester.startGesture(from);
    await drag.moveBy(const Offset(0, -30));
    await tester.pump();
    await drag.moveTo(to);
    await tester.pumpAndSettle();
    await drag.up();
    await tester.pumpAndSettle();

    // One in the palette, one now in the stack.
    expect(find.text('ตอบกลับคนส่ง'), findsNWidgets(2));
  });
}
