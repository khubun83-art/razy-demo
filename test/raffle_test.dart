import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/pages/raffle_page.dart';
import 'package:razybot/pages/redeem_page.dart';
import 'package:razybot/state/progress.dart';
import 'package:razybot/state/raffle.dart';
import 'package:razybot/widgets/primary_button.dart';

class _Fake implements RaffleStore {
  final saved = <RaffleEntry>[];
  String? drawnFor;

  @override
  Future<Raffle?> current() async => Raffle(
    round: 1,
    title: 'รางวัล',
    minXp: 0,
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
  Future<void> start(String title, int cost, List<String> choices) async {}
  @override
  Future<String> draw(Raffle raffle, RaffleEntry winner, String reward) async {
    drawnFor = winner.uid;
    return 'CODE';
  }

  @override
  Future<String> createCode(String reward) async => 'CODE';
  @override
  Future<String?> redeem(String code, String uid) async =>
      code == 'ABCDEF2345' ? '50 บาท' : null;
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
    await tester.enterText(
      find.byKey(const ValueKey('raffle-reward')),
      '50 บาท',
    );
    await tester.tap(find.text('หมุนวงล้อ'));
    await tester.pumpAndSettle();
    expect(store.drawnFor, 'u');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a code shows its prize', (tester) async {
    _tall(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: RedeemPage(store: _Fake(), uid: 'u'),
      ),
    );
    await tester.enterText(find.byType(TextFormField), 'a/b');
    await tester.tap(find.byType(PrimaryButton));
    await tester.pump();
    expect(find.text('ใส่โค้ดให้ถูกต้อง'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'abcdef2345');
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text('50 บาท'), findsOneWidget);
  });
}
