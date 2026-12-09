import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/error_help.dart';
import 'package:razybot/pages/run_page.dart';

void main() {
  test('a wrong token is explained', () {
    final tips = explainErrors(
      'discord.errors.LoginFailure: Improper token has been passed.',
    );
    expect(tips.single, contains('Token'));
  });

  test('missing intents point to the Developer Portal', () {
    final tips = explainErrors(
      'discord.errors.PrivilegedIntentsRequired: Shard ID None is requesting privileged intents',
    );
    expect(tips.single, contains('Developer Portal'));
    expect(tips.single, contains('Message Content'));
  });

  test('syntax errors name the line', () {
    final tips = explainErrors(
      '  File "main.py", line 9\n    print(\\777\\)\nSyntaxError: unexpected character after line continuation character',
    );
    expect(tips.single, contains('บรรทัด 9'));
  });

  test('a missing name is quoted back', () {
    final tips = explainErrors("NameError: name 'clinet' is not defined");
    expect(tips.single, contains('clinet'));
  });

  test('missing permissions and no internet', () {
    expect(
      explainErrors(
        'discord.errors.Forbidden: 403 Forbidden (error code: 50013): Missing Permissions',
      ).single,
      contains('สิทธิ์'),
    );
    expect(
      explainErrors(
        'aiohttp.client_exceptions.ClientConnectorError: Cannot connect to host discord.com',
      ).single,
      contains('อินเทอร์เน็ต'),
    );
  });

  test('missing module and indentation', () {
    expect(
      explainErrors("ModuleNotFoundError: No module named 'requests'").single,
      contains('requests'),
    );
    expect(
      explainErrors(
        'IndentationError: expected an indented block after function definition on line 5',
      ).single,
      contains('ย่อหน้า'),
    );
  });

  test('plain output has no tips, and a tip is not repeated', () {
    expect(explainErrors('บอทออนไลน์แล้ว'), isEmpty);
    expect(
      explainErrors(
        'LoginFailure: Improper token\nLoginFailure: Improper token',
      ),
      hasLength(1),
    );
  });

  testWidgets('the console shows a Thai tip under an error', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 2;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('razybot/python'),
      (call) async => {
        'running': false,
        'output':
            'discord.errors.LoginFailure: Improper token has been passed.',
      },
    );
    await tester.pumpWidget(const MaterialApp(home: RunPage()));
    await tester.enterText(
      find.byKey(const ValueKey('code-editor')),
      'print(1)',
    );
    await tester.enterText(find.byType(TextField).first, 'x');
    await tester.tap(find.text('รันบอท'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Token ไม่ถูกต้อง'), findsOneWidget);
  });
}
