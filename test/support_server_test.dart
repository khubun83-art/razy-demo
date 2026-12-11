import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/blocks.dart';
import 'package:razybot/data/server_setup.dart';
import 'package:razybot/data/support_server.dart';
import 'package:razybot/data/templates.dart';

void main() {
  test('/register adds its own role and replaces the template command', () {
    const setup = ServerSetup(
      register: true,
      registerRole: 'VIP',
      registerQuestions: ['ชื่อเกม'],
      roles: [],
    );
    expect(ServerSetup.decode(setup.encode()).allRoles.single.name, 'VIP');
    final code = generatePython([
      TriggerBlock(
        TriggerType.command,
        value: '/setup',
        actions: [ActionBlock(ActionType.serverSetup, setup.encode())],
      ),
      ...combineTemplates(botTemplates.where((t) => !t.adminOnly), const {}),
    ]);
    expect('name="register"'.allMatches(code), hasLength(1));
    expect(code, contains('REGISTER_ROLE = "VIP"'));
    final out = Platform.environment['BOT_OUT_ALL'];
    if (out != null) File(out).writeAsStringSync(code);
  });

  test('the support bot has registration, answers and a command room', () {
    final back = ServerSetup.decode(supportSetup.encode());
    expect(back.commandOnly, isTrue);
    expect(back.faq.length, 6);
    final code = generatePython(supportBlocks());
    for (final part in [
      'name="faq"',
      'name="ticket"',
      'name="getrole"',
      'reason = "ห้องนี้ใช้คำสั่ง / เท่านั้น"',
      '"ประกาศ"',
      'message_content = True',
    ]) {
      expect(code, contains(part));
    }
    // For checking with Python outside the tests.
    final out = Platform.environment['BOT_OUT'];
    if (out != null) File(out).writeAsStringSync(code);
  });
}
