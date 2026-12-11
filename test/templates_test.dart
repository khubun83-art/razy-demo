import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/blocks.dart';
import 'package:razybot/data/bot_sim.dart';
import 'package:razybot/data/templates.dart';

void main() {
  test('every template builds allowed blocks that survive saving', () {
    for (final t in botTemplates) {
      final blocks = t.build({TemplateField.room: '#bots'});
      for (final b in blocks) {
        // Link blocking watches every room.
        final everywhere =
            t.title == 'บอทดูแลเซิร์ฟเวอร์' && b.type == TriggerType.contains;
        expect(
          b.room,
          !everywhere && t.fields.contains(TemplateField.room) ? 'bots' : '',
        );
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
    expect(sim.message('/dice'), isEmpty);
    sim.room = 'games';
    expect(sim.message('/dice'), hasLength(1));
  });

  test('switched-on questions become a form on a slash command', () {
    final register = botTemplates.firstWhere((t) => t.title == 'บอทลงทะเบียน');
    final blocks = register.build(
      {},
      on: {TemplateOption.askName, TemplateOption.askAge},
    );
    expect(blocks.last.actions.first.type, ActionType.ask);
    expect(generatePython(blocks), contains('send_modal(Form'));
    expect(generatePython(blocks), contains('label="อายุ"'));
    expect(generateJavaScript(blocks), contains('showModal('));
    expect(generateJavaScript(blocks), contains('isModalSubmit()'));
    expect(
      register.build({}, on: {}).last.actions.map((a) => a.type),
      isNot(contains(ActionType.ask)),
    );
  });

  test('combined templates list their commands in one /help', () {
    final blocks = combineTemplates(botTemplates, {
      TemplateField.name: 'RazySupport',
    });
    final slash = [
      for (final b in blocks)
        if (b.isSlash) b.slashName,
    ];
    expect(slash.where((n) => n == 'help'), hasLength(1));
    expect(slash.where((n) => n == 'register'), hasLength(1));
    final help = blocks.firstWhere((b) => b.slashName == 'help');
    expect(help.actions.last.value, contains('/report'));
    final py = generatePython(blocks);
    expect(py, contains('name="razy-staff"'));
    expect(py, contains('AllowedMentions.none()'));
  });
}
