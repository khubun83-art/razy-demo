import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/blocks.dart';
import 'package:razybot/data/server_setup.dart';
import 'package:razybot/data/support_server.dart';

void main() {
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
