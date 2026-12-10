import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/slash_snippets.dart';
import 'package:razybot/pages/run_page.dart';

void main() {
  test('only a /word at the start of a line counts', () {
    expect(slashAt('a\n/sub', 6)?.query, 'sub');
    expect(slashAt('x = a / b', 9), isNull);
    expect(slashAt('/sub more', 4), isNull);
    expect(slashAt('', 0), isNull);
  });

  testWidgets('typing / offers subcommand and inserts it', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: RunPage(code: 'bot.run(1)\n')),
    );
    final editor = find.byKey(const ValueKey('code-editor'));
    await tester.enterText(editor, '/sub\nbot.run(1)\n');
    final field = tester.widget<TextField>(editor);
    field.controller!.selection = const TextSelection.collapsed(offset: 4);
    await tester.pump();
    await tester.tap(find.text('/subcommand'));
    await tester.pump();
    final code = field.controller!.text;
    expect(code, startsWith('from discord import app_commands'));
    expect(code, contains('bot.tree.add_command(shop)'));
    expect(code.indexOf('add_command'), lessThan(code.indexOf('bot.run(')));
    expect(find.text('/subcommand'), findsNothing);
  });
}
