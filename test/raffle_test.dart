import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/survey.dart';
import 'package:razybot/pages/claims_page.dart';
import 'package:razybot/pages/raffle_page.dart';
import 'package:razybot/pages/redeem_page.dart';
import 'package:razybot/state/progress.dart';
import 'package:razybot/state/raffle.dart';

class _Fake implements RaffleStore {
  Spin? saved;
  String? granted;
  String phone = '';
  bool taken = false;

  /// The roll the next spin gets.
  int roll = 3;

  @override
  Future<Raffle?> current() async => const Raffle(
    round: 1,
    title: 'รางวัล',
    odds: [Odds('ขนม', 10), Odds('20 XP', 10, xp: 20)],
  );
  @override
  Future<Spin?> spun(String uid, int round) async => saved;
  @override
  Future<Spin> spin(String uid, String name, int round) async =>
      saved = Spin(uid, name, 'CODE', roll);
  @override
  Future<void> grant(Raffle raffle, Spin spin) async {
    final wheel = wheelOf(raffle.odds);
    final won = wheel[landing(wheel, spin.roll)];
    if (won.title.isNotEmpty && won.xp == 0) granted = spin.code;
  }

  @override
  Future<List<Spin>> spins(int round) async => [];
  @override
  Future<void> start(Raffle next) async {}

  @override
  Future<String> createCode(Prize prize) async => 'CODE';
  @override
  Future<PrizeCode?> lookup(String code, String uid) async => PrizeCode(
    code,
    const Prize('50 บาท', money: true),
    claimedBy: taken ? uid : '',
    phone: phone,
  );
  @override
  Future<void> claim(String code, String uid, String number) async {
    taken = true;
    phone = number;
  }

  @override
  Future<bool> surveyed(String uid) async => false;
  @override
  Future<List<PrizeCode>> claims() async => [];
  String sentSlip = '';
  String sentNote = '';

  @override
  Future<void> markPaid(
    String code, {
    String slip = '',
    String note = '',
  }) async {
    sentSlip = slip;
    sentNote = note;
  }

  @override
  Future<String> news() async => '';
  @override
  Future<void> setNews(String text) async {}
}

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  test('only a real gift link passes', () {
    expect(validGiftLink('https://gift.truemoney.com/campaign/?v=x'), isTrue);
    expect(validGiftLink('https://gift.truemoney.com.evil.io/'), isFalse);
  });

  test('the welcome bonus pays for one spin, once', () {
    final progress = LearnerProgress()
      ..claimWelcome()
      ..claimWelcome();
    expect(progress.coins, 30);
    expect(progress.spendCoins(30), isTrue);
    expect(progress.spendCoins(1), isFalse);
  });

  for (final (roll, text) in [
    (3, 'คุณได้ ขนม!'),
    (15, 'คุณได้ 20 XP'),
    (50, 'ขอบคุณที่ร่วมสนุก'),
  ]) {
    testWidgets('the player spins once, rolling $roll', (tester) async {
      _tall(tester);
      final store = _Fake()..roll = roll;
      final progress = LearnerProgress()..claimWelcome();
      await tester.pumpWidget(
        ProgressScope(
          progress: progress,
          child: MaterialApp(
            home: RafflePage(store: store, uid: 'u', name: 'น', admin: false),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('หมุนวงล้อ (30 เหรียญ)'));
      await tester.pumpAndSettle();
      // Only an XP part changes the XP; 20 also meets the daily goal (+10).
      expect(progress.xp, roll == 15 ? 60 : 30);
      expect(find.textContaining(text), findsWidgets);
      expect(store.granted, roll == 3 ? 'CODE' : null);
      expect(find.text('หมุนวงล้อ (30 เหรียญ)'), findsNothing);
    });
  }

  testWidgets('money needs a phone number before it is claimed', (
    tester,
  ) async {
    _tall(tester);
    final store = _Fake();
    await tester.pumpWidget(
      MaterialApp(
        home: RedeemPage(store: store, uid: 'u', code: 'ABCDEF2345'),
      ),
    );
    await tester.tap(find.text('ตรวจโค้ด'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ยืนยันรับรางวัล'));
    await tester.pump();
    expect(store.taken, isFalse);
    await tester.enterText(
      find.byKey(const ValueKey('redeem-phone')),
      '0812345678',
    );
    await tester.tap(find.text('ยืนยันรับรางวัล'));
    await tester.pumpAndSettle();
    expect(store.phone, '0812345678');
    expect(find.textContaining('ภายใน 24 ชั่วโมง'), findsOneWidget);
  });

  test('the wheel is divided by percent, the rest wins nothing', () {
    final wheel = wheelOf(const [Odds('a', 10), Odds('b', 30)]);
    expect(wheel.last.title, '');
    expect(wheel.last.percent, 60);
    expect([0, 9, 10, 39, 40, 99].map((r) => landing(wheel, r)), [
      0,
      0,
      1,
      1,
      2,
      2,
    ]);
  });

  testWidgets('the admin sends a slip and a message', (tester) async {
    _tall(tester);
    final store = _Fake();
    await tester.pumpWidget(
      MaterialApp(
        home: SendPrizePage(
          store: store,
          claim: const PrizeCode('CODE', Prize('50', money: true)),
          // A one-pixel PNG.
          pick: (_) async => base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
          ),
        ),
      ),
    );
    await tester.tap(find.text('แนบสลิปโอน'));
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey('prize-note')),
      'ยินดีด้วย',
    );
    await tester.tap(find.text('บันทึกว่าส่งแล้ว'));
    await tester.pump();
    expect(store.sentSlip, isNotEmpty);
    expect(store.sentNote, 'ยินดีด้วย');
  });

  test('survey averages and spread', () {
    final result = summarise(
      ['a'],
      [
        [4],
        [5],
        [1, 1],
      ],
    );
    expect(result.people, 2);
    expect(result.rows.first.mean, 4.5);
    expect(result.rows.first.sd, closeTo(0.707, 0.001));
  });
}
