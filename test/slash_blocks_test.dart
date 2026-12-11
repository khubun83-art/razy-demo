import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/blocks.dart';

void main() {
  final blocks = [
    TriggerBlock(
      TriggerType.command,
      actions: [ActionBlock(ActionType.send, 'pong')],
    ),
    TriggerBlock(
      TriggerType.startsWith,
      value: '/Say Now!',
      channel: 'bots',
      actions: [
        ActionBlock(ActionType.echo),
        ActionBlock(ActionType.delete),
        ActionBlock(ActionType.image),
      ],
    ),
  ];

  test('a slash block becomes a real slash command', () {
    expect(blocks[1].slashName, 'say-now');
    expect(blocks[1].allowed, isNot(contains(ActionType.delete)));
    final py = generatePython(blocks);
    expect(py, contains('@tree.command(name="ping"'));
    expect(py, contains('await tree.sync(guild=guild)'));
    expect(py, contains('text: str = ""'));
    expect(py, isNot(contains('on_message')));
    final js = generateJavaScript(blocks);
    expect(js, contains('interaction.commandName === "say-now"'));
    expect(js, contains('guild.commands.set(commands)'));
    expect(js, isNot(contains('MessageCreate')));
  });

  test('only https pictures are used', () {
    final py = generatePython([
      TriggerBlock(
        TriggerType.command,
        actions: [ActionBlock(ActionType.image, 'javascript:alert(1)')],
      ),
    ]);
    expect(py, contains(mascotUrl));
  });
}
