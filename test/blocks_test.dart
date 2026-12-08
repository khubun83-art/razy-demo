import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/blocks.dart';
import 'package:flutter_application_1/pages/builder_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('generates both languages from blocks', () {
    final blocks = [
      TriggerBlock(
        TriggerType.command,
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
      const MaterialApp(home: Scaffold(body: BuilderPage())),
    );

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.text('ต่อบล็อก'));
    await tap(find.text('กดอีโมจิ'));
    await tap(find.text('ดูโค้ด'));
    expect(find.textContaining('add_reaction'), findsOneWidget);
    await tap(find.text('JavaScript'));
    expect(find.textContaining('message.react'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
