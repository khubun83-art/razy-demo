import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/blocks.dart';
import 'package:razybot/pages/builder_page.dart';
import 'package:razybot/state/progress.dart';

void main() {
  testWidgets('a deleted block can be brought back', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final blocks = [
      TriggerBlock(
        TriggerType.command,
        actions: [ActionBlock(ActionType.send, 'hi')],
      ),
    ];
    await tester.pumpWidget(
      ProgressScope(
        progress: LearnerProgress(),
        child: MaterialApp(
          home: Scaffold(body: BuilderPage(blocks: blocks)),
        ),
      ),
    );
    // The second close button belongs to the action.
    await tester.tap(find.byTooltip('ลบบล็อก').at(1));
    await tester.pumpAndSettle();
    expect(blocks.single.actions, isEmpty);
    await tester.tap(find.text('เลิกทำ'));
    await tester.pumpAndSettle();
    expect(blocks.single.actions.single.value, 'hi');
  });
}
