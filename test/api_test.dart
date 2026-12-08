import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/pages/api_page.dart';

void main() {
  test('the generated API reference covers the common syntax', () {
    final chapters = parseApi(
      File('assets/discord_api.json').readAsStringSync(),
    );
    final all = [
      for (final c in chapters)
        for (final i in c.items) ...i.members.map((m) => m.$1),
    ].join('\n');

    expect(chapters.every((c) => c.items.isNotEmpty), isTrue);
    expect(all, contains('await messageable.send('));
    expect(all, contains('await member.ban('));
    expect(all, contains('async def on_member_join(member):'));
  });
}
