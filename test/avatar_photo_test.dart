import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/avatar_image.dart';
import 'package:razybot/pages/profile_page.dart';
import 'package:razybot/state/progress.dart';

Future<Uint8List> _png(int w, int h) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    ui.Paint()..color = const Color(0xFF8844CC),
  );
  final image = await recorder.endRecording().toImage(w, h);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void main() {
  testWidgets('a good photo becomes a small square picture', (tester) async {
    await tester.runAsync(() async {
      final out = await prepareAvatar(await _png(400, 300));
      final image = await (await ui.instantiateImageCodec(out)).getNextFrame();
      expect(image.image.width, 192);
      expect(image.image.height, 192);
      expect(out.length, lessThan(300000));
    });
  });

  testWidgets('bad files are refused with a reason', (tester) async {
    await tester.runAsync(() async {
      Future<String> refused(Uint8List bytes) async {
        try {
          await prepareAvatar(bytes);
        } on AvatarImageException catch (e) {
          return e.message;
        }
        return '';
      }

      expect(await refused(Uint8List(9 * 1024 * 1024)), contains('8 MB'));
      expect(await refused(Uint8List.fromList([1, 2, 3])), contains('รูปภาพ'));
      expect(await refused(await _png(30, 30)), contains('เล็กเกิน'));
    });
  });

  test('the photo is saved with progress and cleared on sign-out', () async {
    final store = MemoryProgressStore();
    final p = LearnerProgress();
    await p.useStore(store);
    p.setPhoto(Uint8List.fromList([1, 2, 3]));
    expect(p.avatar, 'photo');
    expect(p.photo, [1, 2, 3]);

    p.signOut();
    expect(p.photo, isNull);
    await p.useStore(store);
    expect(p.photo, [1, 2, 3]);
    expect(p.avatar, 'photo');
  });

  testWidgets('choose a photo from the device', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final progress = LearnerProgress();
    final png = (await tester.runAsync(() => _png(300, 300)))!;
    await tester.pumpWidget(
      ProgressScope(
        progress: progress,
        child: MaterialApp(
          home: Scaffold(body: ProfilePage(pickImage: () async => png)),
        ),
      ),
    );
    await tester.tap(find.byTooltip('เปลี่ยนรูปโปรไฟล์'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('เลือกรูปจากเครื่อง'));
    // The engine decodes in real time; futures finish on pump.
    Future<void> until(bool Function() done) async {
      for (var i = 0; i < 50 && !done(); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    await until(() => find.text('ใช้รูปนี้').evaluate().isNotEmpty);
    await tester.tap(find.text('ใช้รูปนี้'));
    await until(() => progress.avatar != null);

    expect(progress.avatar, 'photo');
    expect(progress.photo, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a refused photo shows why and changes nothing', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final progress = LearnerProgress();
    await tester.pumpWidget(
      ProgressScope(
        progress: progress,
        child: MaterialApp(
          home: Scaffold(
            body: ProfilePage(
              pickImage: () async => Uint8List.fromList([1, 2, 3]),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('เปลี่ยนรูปโปรไฟล์'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('เลือกรูปจากเครื่อง'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('ไม่ใช่ไฟล์รูปภาพ'), findsOneWidget);
    expect(progress.avatar, isNull);
  });

  test('only emoji avatars go to the public ranking', () {
    expect(rankAvatar('cat'), 'cat');
    expect(rankAvatar('photo'), isNull);
    expect(rankAvatar('google'), isNull);
    expect(rankAvatar(null), isNull);
  });
}
