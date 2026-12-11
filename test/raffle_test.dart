import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/pages/raffle_page.dart';
import 'package:razybot/state/progress.dart';
import 'package:razybot/state/raffle.dart';

class _Fake implements RaffleStore {
  final saved = <RaffleEntry>[];

  @override
  Future<Raffle?> current() async =>
      const Raffle(round: 1, title: 'รางวัล', minXp: 0, drawn: false);
  @override
  Future<bool> entered(String uid, int round) async => saved.isNotEmpty;
  @override
  Future<void> enter(int round, RaffleEntry entry) async => saved.add(entry);
  @override
  Future<String?> prize(String uid, int round) async => null;
  @override
  Future<List<RaffleEntry>> entries(int round) async => saved;
  @override
  Future<void> start(String title, int minXp) async {}
  @override
  Future<RaffleEntry> draw(Raffle raffle, String link) async => saved.first;
}

void main() {
  test('phone numbers and gift links are checked', () {
    expect(validPhone('0812345678'), isTrue);
    expect(validPhone('12345'), isFalse);
    expect(validGiftLink('https://gift.truemoney.com/campaign/?v=x'), isTrue);
    expect(validGiftLink('https://gift.truemoney.com.evil.io/'), isFalse);
  });

  testWidgets('entering needs a phone number and consent', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = _Fake();
    await tester.pumpWidget(
      ProgressScope(
        progress: LearnerProgress(),
        child: MaterialApp(
          home: RafflePage(store: store, uid: 'u', name: 'n', admin: false),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('raffle-phone')),
      '0812345678',
    );
    await tester.tap(find.text('เข้าร่วมชิงโชค'));
    await tester.pump();
    expect(store.saved, isEmpty);
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.text('เข้าร่วมชิงโชค'));
    await tester.pumpAndSettle();
    expect(store.saved.single.phone, '0812345678');
    expect(find.textContaining('รอประกาศผล'), findsOneWidget);
  });
}
