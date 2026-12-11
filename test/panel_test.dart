import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/blocks.dart';
import 'package:razybot/data/key_hash.dart';

void main() {
  test('role panel checks keys by hash and keeps them when saved', () async {
    final hash = await hashKey('abc');
    expect(hash, startsWith('ba7816bf'));
    final block = TriggerBlock(
      TriggerType.command,
      value: '/getrole',
      channel: '#a, b',
      actions: [
        ActionBlock(ActionType.rolePanel)..keys = [hash],
      ],
    );
    expect(block.rooms, ['a', 'b']);
    final saved = blocksFromJson(blocksToJson([block]));
    expect(saved.single.actions.single.keys, [hash]);
    final py = generatePython(saved);
    expect(py, contains(hash));
    expect(py, contains('private_thread'));
    expect(generateJavaScript(saved), contains('createHash'));
  });

  test('a picture from the phone is uploaded as a file', () {
    final py = generatePython([
      TriggerBlock(
        TriggerType.command,
        value: '!p',
        actions: [ActionBlock(ActionType.image, '/data/p.png')],
      ),
    ]);
    expect(py, contains('discord.File("/data/p.png"'));
  });
}
