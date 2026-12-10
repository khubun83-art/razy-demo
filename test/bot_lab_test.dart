import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/blocks.dart';
import 'package:razybot/data/bot_sim.dart';
import 'package:razybot/pages/bot_lab_page.dart';

void main() {
  final blocks = [
    TriggerBlock(
      TriggerType.command,
      value: '!vip',
      actions: [
        ActionBlock.when(
          Condition.isAdmin,
          null,
          [ActionBlock(ActionType.send, 'สวัสดีแอดมิน')],
          [ActionBlock(ActionType.reply, 'ไม่มีสิทธิ์')],
        ),
      ],
    ),
    TriggerBlock(
      TriggerType.startsWith,
      value: '!say',
      actions: [
        ActionBlock.repeat('2', [ActionBlock(ActionType.echo)]),
      ],
    ),
    TriggerBlock(
      TriggerType.join,
      actions: [ActionBlock(ActionType.count, 'ตอนนี้มี')],
    ),
  ];

  test('the pretend bot follows the blocks', () {
    final sim = BotSim(blocks, random: Random(1));
    expect(sim.commands, ['!vip', '!say']);
    expect(sim.message('!vip').single.text, contains('ไม่มีสิทธิ์'));
    sim.isAdmin = true;
    expect(sim.message('!vip').single.text, 'สวัสดีแอดมิน');
    expect([for (final e in sim.message('!say hi')) e.text], ['hi', 'hi']);
    expect(sim.event(TriggerType.join).single.text, 'ตอนนี้มี 6');
    expect(sim.message('hello'), isEmpty);
  });

  test('every block can be played', () {
    final sim = BotSim([
      TriggerBlock(
        TriggerType.contains,
        value: 'x',
        actions: [for (final a in ActionType.values) ActionBlock(a)],
      ),
    ]);
    expect(sim.message('x'), isNotEmpty);
  });

  testWidgets('tapping a command chip shows the bot answering', (tester) async {
    await tester.pumpWidget(MaterialApp(home: BotLabPage(blocks: blocks)));
    await tester.tap(find.byKey(const ValueKey('try-!vip')));
    await tester.pumpAndSettle();
    expect(find.textContaining('ไม่มีสิทธิ์'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('lab-input')), 'zzz');
    await tester.tap(find.byTooltip('ส่ง'));
    await tester.pumpAndSettle();
    expect(find.text('ไม่มีบล็อกไหนตอบข้อความนี้'), findsOneWidget);
  });
}
