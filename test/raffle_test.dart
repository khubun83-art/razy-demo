import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/survey.dart';
import 'package:razybot/pages/raffle_page.dart';
import 'package:razybot/pages/redeem_page.dart';
import 'package:razybot/state/progress.dart';
import 'package:razybot/state/raffle.dart';

class _Fake implements RaffleStore {
  final saved = <RaffleEntry>[];
  String? drawnFor;
  String phone = '';
  bool taken = false;

  @override
  Future<Raffle?> current() async => Raffle(
    round: 1,
    title: 'รางวัล',
    drawn: drawnFor != null,
    choices: const ['ขนม', 'เงิน'],
  );
  @override
  Future<bool> entered(String uid, int round) async => saved.isNotEmpty;
  @override
  Future<void> enter(int round, RaffleEntry entry) async => saved.add(entry);
  @override
  Future<String?> prize(String uid, int round) async => null;
  @override
  Future<List<RaffleEntry>> entries(int round) async => saved;
  @override
  Future<void> start(Raffle next) async {}
  @override
  Future<String> draw(Raffle raffle, RaffleEntry winner) async {
    drawnFor = winner.uid;
    return 'CODE';
  }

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
  @override
  Future<void> markPaid(String code) async {}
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

  test('the welcome bonus pays for one ticket, once', () {
    final progress = LearnerProgress()
      ..claimWelcome()
      ..claimWelcome();
    expect(progress.coins, 30);
    expect(progress.spendCoins(30), isTrue);
    expect(progress.spendCoins(1), isFalse);
  });

  testWidgets('buy a ticket, then the admin spins with one player', (
    tester,
  ) async {
    _tall(tester);
    final store = _Fake();
    final progress = LearnerProgress()..claimWelcome();
    await tester.pumpWidget(
      ProgressScope(
        progress: progress,
        child: MaterialApp(
          home: RafflePage(store: store, uid: 'u', name: 'น้อง', admin: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ซื้อสิทธิ์ 30 เหรียญ'));
    await tester.pump();
    expect(store.saved, isEmpty);
    await tester.tap(find.text('ขนม'));
    await tester.tap(find.text('ซื้อสิทธิ์ 30 เหรียญ'));
    await tester.pumpAndSettle();
    expect(store.saved.single.choice, 'ขนม');
    expect(progress.coins, 0);
    await tester.tap(find.text('หมุนวงล้อ'));
    await tester.pumpAndSettle();
    expect(store.drawnFor, 'u');
    expect(tester.takeException(), isNull);
  });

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

  test('prizes come up by their percent', () {
    const odds = [Odds('a', 10), Odds('b', 90)];
    expect(pickOdds(odds, 0)?.title, 'a');
    expect(pickOdds(odds, 9)?.title, 'a');
    expect(pickOdds(odds, 10)?.title, 'b');
    expect(pickOdds(odds, 99)?.title, 'b');
    expect(pickOdds(const [], 5), isNull);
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
