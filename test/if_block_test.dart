import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/blocks.dart';
import 'package:flutter_application_1/pages/builder_page.dart';
import 'package:flutter_test/flutter_test.dart';

List<TriggerBlock> _stack(ActionBlock block) => [
  TriggerBlock(TriggerType.command, actions: [block]),
];

void main() {
  test('if/else nests its blocks in both languages', () {
    final blocks = _stack(
      ActionBlock.when(
        Condition.hasRole,
        'แอดมิน',
        [ActionBlock(ActionType.send, 'yes')],
        [
          ActionBlock.when(Condition.chance, '30', [
            ActionBlock(ActionType.wait, '1'),
          ]),
        ],
      ),
    );
    final py = generatePython(blocks);
    expect(py, startsWith('import asyncio\nimport os\nimport random\n'));
    expect(
      py,
      contains(
        '        if message.guild and discord.utils.get(message.author.roles, name="แอดมิน"):\n'
        '            await message.channel.send("yes")\n'
        '        else:\n'
        '            if random.random() * 100 < 30:\n'
        '                await asyncio.sleep(1)\n',
      ),
    );
    final js = generateJavaScript(blocks);
    expect(js, contains('node:timers/promises'));
    expect(
      js,
      contains(
        '    if (message.member?.roles.cache.some((r) => r.name === "แอดมิน")) {\n'
        '      await message.channel.send("yes");\n'
        '    } else {\n'
        '      if (Math.random() * 100 < 30) {\n'
        '        await sleep(1000);\n'
        '      }\n'
        '    }\n',
      ),
    );
  });

  test('an empty branch is still valid Python', () {
    final py = generatePython(
      _stack(ActionBlock.when(Condition.contains, 'hi')),
    );
    expect(py, contains('if "hi" in message.content:\n            pass\n'));
    expect(py, isNot(contains('else:')));
  });

  test('admin check works in both languages', () {
    final blocks = _stack(ActionBlock.when(Condition.isAdmin));
    expect(
      generatePython(blocks),
      contains('message.author.guild_permissions.administrator'),
    );
    expect(
      generateJavaScript(blocks),
      contains('message.member?.permissions.has("Administrator")'),
    );
  });

  test('if/else is only offered under message triggers', () {
    expect(TriggerType.command.actions, contains(ActionType.when));
    expect(TriggerType.join.actions, isNot(contains(ActionType.when)));
    expect(TriggerType.ready.actions, isNot(contains(ActionType.when)));
  });

  testWidgets('drag a block into the if branch', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final when = ActionBlock(ActionType.when);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: BuilderPage(blocks: _stack(when))),
      ),
    );

    final from = tester.getCenter(find.text('ตอบกลับคนส่ง'));
    final to = tester.getCenter(find.text('วางบล็อกตรงนี้').first);
    final drag = await tester.startGesture(from);
    await drag.moveBy(const Offset(0, -30));
    await tester.pump();
    await drag.moveTo(to);
    await tester.pumpAndSettle();
    await drag.up();
    await tester.pumpAndSettle();

    expect(when.then.single.type, ActionType.reply);
    expect(when.otherwise, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
