import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/blocks.dart';
import 'package:flutter_application_1/pages/builder_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final blocks = [
    TriggerBlock(
      TriggerType.command,
      actions: [
        ActionBlock(ActionType.mention, 'hi'),
        ActionBlock(ActionType.pin),
        ActionBlock(ActionType.typing, '2'),
        ActionBlock.repeat('3', [ActionBlock(ActionType.send, 'x')]),
        ActionBlock(ActionType.nick, 'N'),
      ],
    ),
  ];

  test('new message blocks make Python', () {
    final py = generatePython(blocks);
    expect(
      py,
      contains('await message.channel.send(message.author.mention + " hi")'),
    );
    expect(py, contains('await message.pin()'));
    expect(
      py,
      contains(
        '        async with message.channel.typing():\n'
        '            await asyncio.sleep(2)\n',
      ),
    );
    expect(
      py,
      contains(
        '        for _ in range(3):\n'
        '            await message.channel.send("x")\n',
      ),
    );
    expect(
      py,
      contains(
        '        if message.guild:\n'
        '            try:\n'
        '                await message.author.edit(nick="N")\n'
        '            except discord.Forbidden:\n'
        '                pass\n',
      ),
    );
    expect(py, startsWith('import asyncio\n'));
  });

  test('new message blocks make JavaScript', () {
    final js = generateJavaScript(blocks);
    expect(
      js,
      contains(
        'await message.channel.send(message.author.toString() + " hi");',
      ),
    );
    expect(js, contains('await message.pin();'));
    expect(
      js,
      contains(
        '    await message.channel.sendTyping();\n'
        '    await sleep(2000);\n',
      ),
    );
    expect(
      js,
      contains(
        '    for (let i = 0; i < 3; i++) {\n'
        '      await message.channel.send("x");\n'
        '    }\n',
      ),
    );
    expect(
      js,
      contains('await message.member?.setNickname("N").catch(() => {});'),
    );
    expect(js, contains('node:timers/promises'));
  });

  test('repeat count stays between 1 and 10', () {
    String py(String n) => generatePython([
      TriggerBlock(
        TriggerType.command,
        actions: [
          ActionBlock.repeat(n, [ActionBlock(ActionType.send)]),
        ],
      ),
    ]);
    expect(py('99'), contains('range(10)'));
    expect(py('abc'), contains('range(1)'));
    expect(py('0'), contains('range(1)'));
  });

  test('status and leave blocks', () {
    final ready = [
      TriggerBlock(
        TriggerType.ready,
        actions: [ActionBlock(ActionType.status, 'razybot')],
      ),
      TriggerBlock(
        TriggerType.leave,
        actions: [ActionBlock(ActionType.send, 'bye')],
      ),
    ];
    final py = generatePython(ready);
    expect(
      py,
      contains(
        'await client.change_presence(activity=discord.Game(name="razybot"))',
      ),
    );
    expect(py, contains('async def on_member_remove(member):'));
    expect(py, contains('intents.members = True'));
    final js = generateJavaScript(ready);
    expect(js, contains('client.user.setActivity("razybot");'));
    expect(js, contains('Events.GuildMemberRemove'));
    expect(js, contains('GatewayIntentBits.GuildMembers'));
  });

  test('each trigger offers only blocks that work there', () {
    expect(
      TriggerType.command.actions,
      containsAll([
        ActionType.typing,
        ActionType.pin,
        ActionType.nick,
        ActionType.repeat,
        ActionType.mention,
      ]),
    );
    expect(TriggerType.command.actions, isNot(contains(ActionType.status)));
    expect(TriggerType.ready.actions, contains(ActionType.status));
    expect(TriggerType.ready.actions, isNot(contains(ActionType.send)));
    expect(TriggerType.join.actions, isNot(contains(ActionType.pin)));
    expect(TriggerType.leave.actions, isNot(contains(ActionType.dm)));
    expect(TriggerType.leave.actions, contains(ActionType.send));
  });

  testWidgets('drag a block onto another to swap them', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final one = ActionBlock(ActionType.send, 'one');
    final two = ActionBlock(ActionType.reply, 'two');
    final three = ActionBlock(ActionType.log, 'three');
    final trigger = TriggerBlock(
      TriggerType.command,
      actions: [one, two, three],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: BuilderPage(blocks: [trigger])),
      ),
    );

    // Press the title row: a long press on the text field edits text.
    final from =
        tester.getTopLeft(find.byKey(ObjectKey(one))) + const Offset(100, 22);
    final to =
        tester.getTopLeft(find.byKey(ObjectKey(three))) + const Offset(100, 22);
    final drag = await tester.startGesture(from);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    for (var i = 1; i <= 10; i++) {
      await drag.moveTo(from + (to - from) * (i / 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    await drag.up();
    await tester.pumpAndSettle();

    expect(trigger.actions, [three, two, one]);
    expect(tester.takeException(), isNull);
  });
}
