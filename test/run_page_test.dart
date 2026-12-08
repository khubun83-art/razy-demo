import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/pages/run_page.dart';

void main() {
  testWidgets('runs the edited code and shows the output', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 2;
    String? sent;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('razybot/python'),
      (call) async {
        if (call.method == 'run') {
          sent = (call.arguments as Map)['code'] as String;
        }
        return {'running': false, 'output': sent == null ? '' : 'done'};
      },
    );

    await tester.pumpWidget(const MaterialApp(home: RunPage()));
    await tester.enterText(
      find.byKey(const ValueKey('code-editor')),
      'print(1)',
    );
    await tester.tap(find.text('รันบอท'));
    await tester.pumpAndSettle();

    expect(sent, 'print(1)');
    expect(find.text('done'), findsOneWidget);
  });

  test('snippets go above bot.run', () {
    final code = insertSnippet(botTemplate, botSnippets['Embed']!);
    expect(code.indexOf('def info'), lessThan(code.indexOf('bot.run(')));
  });
}
