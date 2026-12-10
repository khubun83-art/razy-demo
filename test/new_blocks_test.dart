import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/blocks.dart';

void main() {
  test('new blocks generate code for every trigger that offers them', () {
    final blocks = [
      for (final trigger in TriggerType.values)
        TriggerBlock(
          trigger,
          actions: [
            for (final a in trigger.actions)
              if (a != ActionType.when && a != ActionType.repeat)
                ActionBlock(a),
            if (trigger.isMessage)
              ActionBlock.when(Condition.longerThan, null, [
                ActionBlock(ActionType.timeout),
              ]),
          ],
        ),
    ];
    final py = generatePython(blocks);
    final js = generateJavaScript(blocks);
    expect(py, contains('import datetime'));
    expect(py, contains('len(message.content) > 100'));
    expect(py, contains('random.randint(1, 6)'));
    expect(js, contains('message.content.length > 100'));
    expect(js, contains('startThread'));
    // Kept so the output can be syntax-checked by Python and Node.
    File('build/gen_blocks.py').writeAsStringSync(py);
    File('build/gen_blocks.js').writeAsStringSync(js);
  });
}
