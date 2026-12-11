import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:razybot/data/blocks.dart';
import 'package:razybot/data/slip.dart';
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
  Future<Map<String, String>> payQr() async => {};
  @override
  Future<void> pay(
    String uid,
    String method,
    String slip,
    String slipRef,
    bool slipQr,
  ) async {}
  @override
  Future<void> setPayment(String text) async {}
  @override
  Future<void> setPayQr(String method, String image) async {}
  @override
  Future<void> confirmPayment(String uid) async {}
  @override
  Future<void> refuseSlip(String uid, String note) async {}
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

/// A white picture with a QR code holding [text].
Uint8List _slip(String text) {
  final code = QrImage(
    QrCode.fromData(data: text, errorCorrectLevel: QrErrorCorrectLevel.M),
  );
  const cell = 6, edge = 4;
  final side = (code.moduleCount + edge * 2) * cell;
  final picture = img.Image(width: side, height: side);
  img.fill(picture, color: img.ColorRgb8(255, 255, 255));
  for (var y = 0; y < code.moduleCount; y++) {
    for (var x = 0; x < code.moduleCount; x++) {
      if (!code.isDark(y, x)) continue;
      img.fillRect(
        picture,
        x1: (x + edge) * cell,
        y1: (y + edge) * cell,
        x2: (x + edge + 1) * cell - 1,
        y2: (y + edge + 1) * cell - 1,
        color: img.ColorRgb8(0, 0, 0),
      );
    }
  }
  return img.encodePng(picture);
}

void main() {
  test('a slip is named by its QR code, not by the picture', () async {
    final bytes = _slip('0041000600000101030040220TXN123');
    expect(readSlipQr(bytes), '0041000600000101030040220TXN123');
    final found = await slipReference(bytes);
    expect(found.hasQr, isTrue);
    expect(found.ref, hasLength(64));
    final plain = img.encodePng(img.Image(width: 50, height: 50));
    expect((await slipReference(plain)).hasQr, isFalse);
  });

  test('only a picture with a slip code is accepted', () {
    const body = '0041000600000101030040220TXN1234567890125102TH9104';
    final real = '$body${crc16(body)}';
    expect(crc16('123456789'), '29B1');
    expect(slipProblem(_slip(real), 'promptpay'), isNull);
    expect(slipProblem(_slip('hello'), 'promptpay'), isNotNull);
    expect(slipProblem(_slip('00020101021129370016'), 'truemoney'), isNotNull);
    final photo = img.encodePng(img.Image(width: 80, height: 80));
    expect(slipProblem(photo, 'truemoney'), isNotNull);
  });

  test('slips are checked in two rounds a day', () {
    String at(int hour) => reviewRound(DateTime(2026, 12, 13, hour));
    expect(at(8), contains('12:00 วันนี้'));
    expect(at(15), contains('19:00'));
    expect(at(22), contains('พรุ่งนี้'));
  });

  testWidgets('applying asks for details, and payment comes later', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = _Fake();
    await tester.pumpWidget(
      ProgressScope(
        progress: LearnerProgress(),
        child: MaterialApp(
          home: DevApplyPage(store: store, uid: 'u', account: 'a@b.co'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final (key, text) in [
      ('dev-name', 'n'),
      ('dev-contact', 'n#1'),
      ('dev-age', '20'),
      ('dev-about', 'games'),
    ]) {
      await tester.enterText(find.byKey(ValueKey(key)), text);
    }
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.text('ส่งใบสมัคร'));
    await tester.pumpAndSettle();
    expect(store.saved?.age, 20);
    expect(find.textContaining('รออนุมัติ'), findsOneWidget);
  });
}
