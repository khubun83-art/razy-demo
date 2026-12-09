import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/blocks.dart';
import 'package:razybot/pages/blocks_page.dart';
import 'package:razybot/state/progress.dart';

List<TriggerBlock> _sample() => [
  TriggerBlock(
    TriggerType.command,
    value: '!vip',
    actions: [
      ActionBlock.when(
        Condition.hasRole,
        'VIP',
        [
          ActionBlock.repeat('2', [ActionBlock(ActionType.send, 'hi')]),
        ],
        [ActionBlock(ActionType.reply, 'no')],
      ),
      ActionBlock(ActionType.react, '👍'),
    ],
  ),
  TriggerBlock(
    TriggerType.ready,
    actions: [ActionBlock(ActionType.status, 'x')],
  ),
];

void main() {
  test('blocks survive a round trip through JSON', () {
    final blocks = _sample();
    final back = blocksFromJson(blocksToJson(blocks));
    expect(generatePython(back), generatePython(blocks));
    expect(generateJavaScript(back), generateJavaScript(blocks));
    expect(back[0].actions[0].then[0].then[0].value, 'hi');
  });

  test('unknown or damaged saved blocks are skipped, not fatal', () {
    final back = blocksFromJson([
      {'type': 'gone', 'value': '', 'actions': []},
      {
        'type': 'command',
        'value': '!a',
        'actions': [
          {'type': 'nope'},
        ],
      },
      'junk',
    ]);
    expect(back.length, 1);
    expect(back.single.actions, isEmpty);
  });

  test('projects are saved, listed, loaded and deleted', () async {
    final store = MemoryProgressStore();
    final p = LearnerProgress();
    await p.useStore(store);
    expect(p.saveProject('บอทแรก', _sample()), isTrue);
    expect(p.projectNames, ['บอทแรก']);
    expect(generatePython(p.loadProject('บอทแรก')!), generatePython(_sample()));

    p.signOut();
    expect(p.projectNames, isEmpty);
    await p.useStore(store);
    expect(p.projectNames, ['บอทแรก']);

    p.deleteProject('บอทแรก');
    expect(p.projectNames, isEmpty);
  });

  test('saving under the same name replaces, and ten is the limit', () {
    final p = LearnerProgress();
    p.saveProject('a', _sample());
    p.saveProject('a', []);
    expect(p.projectNames, ['a']);
    expect(p.loadProject('a'), isEmpty);
    for (var i = 0; i < 9; i++) {
      expect(p.saveProject('p$i', _sample()), isTrue);
    }
    expect(p.saveProject('eleventh', _sample()), isFalse);
    expect(p.saveProject('a', _sample()), isTrue);
  });

  test('the draft keeps the work in progress', () async {
    final store = MemoryProgressStore();
    final p = LearnerProgress();
    await p.useStore(store);
    expect(p.draft, isNull);
    p.saveDraft(_sample());
    p.signOut();
    await p.useStore(store);
    expect(generatePython(p.draft!), generatePython(_sample()));
  });

  testWidgets('save a project by name, then open it again', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final progress = LearnerProgress();
    final blocks = _sample();
    await tester.pumpWidget(
      ProgressScope(
        progress: progress,
        child: MaterialApp(home: BlocksPage(blocks: blocks)),
      ),
    );
    await tester.tap(find.byTooltip('บันทึกโปรเจกต์'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'บอทร้านค้า',
    );
    await tester.tap(find.text('บันทึก'));
    await tester.pumpAndSettle();
    expect(progress.projectNames, ['บอทร้านค้า']);

    blocks.clear();
    await tester.tap(find.byTooltip('เปิดโปรเจกต์'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('บอทร้านค้า'));
    await tester.pumpAndSettle();
    expect(blocks.length, 2);
    expect(blocks.first.value, '!vip');
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving the page keeps a draft', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final progress = LearnerProgress();
    await tester.pumpWidget(
      ProgressScope(
        progress: progress,
        child: MaterialApp(home: BlocksPage(blocks: _sample())),
      ),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(progress.draft, isNotNull);
    expect(progress.draft!.length, 2);
  });
}
