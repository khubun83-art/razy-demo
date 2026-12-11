import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/blocks.dart';
import 'package:razybot/data/bot_sim.dart';
import 'package:razybot/data/templates.dart';

void main() {
  test('every template builds allowed blocks that survive saving', () {
    for (final t in botTemplates) {
      final blocks = t.build({TemplateField.room: '#bots'});
      for (final b in blocks) {
        expect(b.room, t.fields.contains(TemplateField.room) ? 'bots' : '');
        for (final a in allActions(b.actions)) {
          expect(b.type.actions, contains(a.type), reason: t.title);
        }
      }
      expect(
        blocksToJson(blocksFromJson(blocksToJson(blocks))),
        blocksToJson(blocks),
      );
      expect(generatePython(blocks), contains('"bots"'));
      expect(generateJavaScript(blocks), contains('"bots"'));
    }
  });

  test('a room limits where the pretend bot answers', () {
    final sim = BotSim(botTemplates[1].build({TemplateField.room: 'games'}));
    expect(sim.rooms, [BotSim.lobby, 'games']);
    expect(sim.message('!dice'), isEmpty);
    sim.room = 'games';
    expect(sim.message('!dice'), hasLength(1));
  });
}
