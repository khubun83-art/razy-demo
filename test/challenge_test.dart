import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/blocks.dart';
import 'package:razybot/data/challenges.dart';
import 'package:razybot/pages/challenges_page.dart';
import 'package:razybot/state/progress.dart';

/// A correct answer for each stage, by id.
Map<String, List<TriggerBlock>> _answers() => {
  'ping': [
    TriggerBlock(
      TriggerType.command,
      value: '!ping',
      actions: [ActionBlock(ActionType.send, 'Pong!')],
    ),
  ],
  'greet': [
    TriggerBlock(
      TriggerType.contains,
      value: 'สวัสดี',
      actions: [ActionBlock(ActionType.reply, 'ดีจ้า')],
    ),
  ],
  'two-steps': [
    TriggerBlock(
      TriggerType.command,
      value: '!hello',
      actions: [
        ActionBlock(ActionType.react, '👋'),
        ActionBlock(ActionType.send, 'hi'),
      ],
    ),
  ],
  'coin': [
    TriggerBlock(
      TriggerType.command,
      value: '!coin',
      actions: [ActionBlock(ActionType.random, 'หัว,ก้อย')],
    ),
  ],
  'welcome': [
    TriggerBlock(
      TriggerType.join,
      actions: [ActionBlock(ActionType.mention, 'ยินดีต้อนรับ')],
    ),
  ],
  'role': [
    TriggerBlock(
      TriggerType.join,
      actions: [ActionBlock(ActionType.role, 'สมาชิก')],
    ),
  ],
  'if-else': [
    TriggerBlock(
      TriggerType.command,
      value: '!vip',
      actions: [
        ActionBlock.when(
          Condition.hasRole,
          'VIP',
          [ActionBlock(ActionType.send, 'ยินดีต้อนรับ VIP')],
          [ActionBlock(ActionType.send, 'ขอเฉพาะ VIP')],
        ),
      ],
    ),
  ],
  'admin-only': [
    TriggerBlock(
      TriggerType.command,
      value: '!admin',
      actions: [
        ActionBlock.when(
          Condition.isAdmin,
          null,
          [ActionBlock(ActionType.send, 'สวัสดีแอดมิน')],
          [ActionBlock(ActionType.reply, 'ไม่มีสิทธิ์')],
        ),
      ],
    ),
  ],
  'dice': [
    TriggerBlock(
      TriggerType.command,
      value: '!roll',
      actions: [ActionBlock(ActionType.dice)],
    ),
  ],
  'members': [
    TriggerBlock(
      TriggerType.command,
      value: '!members',
      actions: [ActionBlock(ActionType.count)],
    ),
  ],
  'thread': [
    TriggerBlock(
      TriggerType.command,
      value: '!talk',
      actions: [ActionBlock(ActionType.thread)],
    ),
  ],
  'too-long': [
    TriggerBlock(
      TriggerType.contains,
      value: 'http',
      actions: [
        ActionBlock.when(
          Condition.longerThan,
          null,
          [ActionBlock(ActionType.delete)],
          [ActionBlock(ActionType.react)],
        ),
      ],
    ),
  ],
};

void main() {
  test('there are eight stages with their own ids', () {
    expect(challenges.length, 12);
    expect(challenges.map((c) => c.id).toSet().length, 12);
    expect(challenges.map((c) => c.id), _answers().keys);
  });

  test('each stage accepts a correct answer', () {
    final answers = _answers();
    for (final c in challenges) {
      expect(c.check(answers[c.id]!), isNull, reason: c.id);
    }
  });

  test('no stage is already solved when it starts', () {
    for (final c in challenges) {
      expect(c.check(c.start()), isNotNull, reason: c.id);
    }
  });

  test('a wrong answer gets a hint that says what is missing', () {
    expect(challenges[0].check([]), contains('!ping'));
    expect(
      challenges[0].check([TriggerBlock(TriggerType.command, value: '!ping')]),
      contains('pong'),
    );
    expect(
      challenges[6].check([
        TriggerBlock(
          TriggerType.command,
          actions: [
            ActionBlock.when(Condition.hasRole, 'x', [
              ActionBlock(ActionType.send),
            ]),
          ],
        ),
      ]),
      contains('ไม่งั้น'),
    );
  });

  test('a different but valid answer is accepted', () {
    // The reply may be sent as a reply block, and !PING is not accepted.
    expect(
      challenges[0].check([
        TriggerBlock(
          TriggerType.command,
          value: ' !ping ',
          actions: [ActionBlock(ActionType.reply, 'PONG')],
        ),
      ]),
      isNull,
    );
    expect(
      challenges[0].check([
        TriggerBlock(
          TriggerType.command,
          value: '!PING',
          actions: [ActionBlock(ActionType.send, 'pong')],
        ),
      ]),
      isNotNull,
    );
  });

  test('a stage pays XP once and is remembered', () async {
    final store = MemoryProgressStore();
    final p = LearnerProgress();
    await p.useStore(store);
    expect(p.completeChallenge('ping'), 15);
    expect(p.completeChallenge('ping'), 0);
    expect(p.xp, 15);
    expect(p.isChallengeDone('ping'), isTrue);
    p.signOut();
    expect(p.isChallengeDone('ping'), isFalse);
    await p.useStore(store);
    expect(p.isChallengeDone('ping'), isTrue);
  });

  Future<LearnerProgress> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final progress = LearnerProgress();
    await tester.pumpWidget(
      ProgressScope(
        progress: progress,
        child: const MaterialApp(home: ChallengesPage()),
      ),
    );
    return progress;
  }

  testWidgets('only the first stage is open at the start', (tester) async {
    await open(tester);
    expect(find.text(challenges[0].title), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsWidgets);
    await tester.tap(find.text(challenges[1].title));
    await tester.pumpAndSettle();
    expect(find.textContaining('ผ่านด่านก่อนหน้า'), findsOneWidget);
  });

  testWidgets('a wrong answer shows the hint, a right one earns XP', (
    tester,
  ) async {
    final progress = await open(tester);
    await tester.tap(find.text(challenges[0].title));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ตรวจคำตอบ'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ยังไม่ถูก'), findsOneWidget);
    expect(progress.xp, 0);

    // Put the right block in place through the real page.
    final page = tester.widget<ChallengePage>(find.byType(ChallengePage));
    page.blocks
      ..clear()
      ..addAll(_answers()['ping']!);
    await tester.tap(find.text('ตรวจคำตอบ'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ผ่านแล้ว'), findsOneWidget);
    expect(progress.xp, 15);
    expect(progress.isChallengeDone('ping'), isTrue);
    expect(tester.takeException(), isNull);
  });
}
