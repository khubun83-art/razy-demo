import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/blocks.dart';
import 'package:razybot/pages/dev_apply_page.dart';
import 'package:razybot/state/community.dart';
import 'package:razybot/state/progress.dart';

class _Fake implements CommunityStore {
  DevApplication? saved;

  @override
  Future<DevApplication?> application(String uid) async => saved;
  @override
  Future<void> apply(DevApplication a) async => saved = a;
  @override
  Future<void> submit(
    String uid,
    String author,
    String title,
    List<TriggerBlock> blocks, {
    String code = '',
  }) async {}
  @override
  Future<String> payment() async => '';
  @override
  Future<void> setPayment(String text) async {}
  @override
  Future<List<SharedTemplate>> approvedTemplates() async => [];
  @override
  Future<List<SharedTemplate>> waitingTemplates() async => [];
  @override
  Future<List<DevApplication>> applications() async => [];
  @override
  Future<void> decide(String uid, bool approve) async {}
  @override
  Future<List<String>> approvedKeys() async => [];
  @override
  Future<void> decideTemplate(String id, bool approve) async {}
}

void main() {
  testWidgets('the paid way only takes a TrueMoney link', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = _Fake();
    await tester.pumpWidget(
      ProgressScope(
        progress: LearnerProgress(),
        child: MaterialApp(
          home: DevApplyPage(store: store, uid: 'u', account: 'a@b.c'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump();
    for (final (key, text) in [
      ('dev-name', 'n'),
      ('dev-contact', 'n#1'),
      ('dev-age', '20'),
      ('dev-about', 'games'),
    ]) {
      await tester.enterText(find.byKey(ValueKey(key)), text);
    }
    await tester.pump();
    final proof = find.byKey(const ValueKey('dev-proof-angpao'));
    await tester.enterText(proof, 'https://evil.example/pay');
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.text('ส่งใบสมัคร'));
    await tester.pump();
    expect(store.saved, isNull);
    await tester.enterText(proof, 'https://gift.truemoney.com/campaign/?v=x');
    await tester.tap(find.text('ส่งใบสมัคร'));
    await tester.pumpAndSettle();
    expect(store.saved?.method, 'angpao');
    expect(store.saved?.age, 20);
    expect(find.textContaining('รออนุมัติ'), findsOneWidget);
  });
}
