import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/avatar_image.dart';
import 'package:razybot/pages/avatar_crop_page.dart';

/// Left half red, right half blue.
Future<Uint8List> _twoColours(int w, int h) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawRect(
    ui.Rect.fromLTWH(0, 0, w / 2, h.toDouble()),
    ui.Paint()..color = const Color(0xFFFF0000),
  );
  canvas.drawRect(
    ui.Rect.fromLTWH(w / 2, 0, w / 2, h.toDouble()),
    ui.Paint()..color = const Color(0xFF0000FF),
  );
  final image = await recorder.endRecording().toImage(w, h);
  return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer
      .asUint8List();
}

Future<int> _centrePixel(Uint8List png) async {
  final image = (await (await ui.instantiateImageCodec(
    png,
  )).getNextFrame()).image;
  final data = (await image.toByteData())!;
  // Nearest the middle, away from the soft edge of the crop.
  return data.getUint32((96 * 192 + 96) * 4);
}

void main() {
  testWidgets('the crop decides which part of the photo is kept', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final raw = await _twoColours(400, 200);
      final left = await prepareAvatar(
        raw,
        crop: const Rect.fromLTWH(0, 0, .5, 1),
      );
      final right = await prepareAvatar(
        raw,
        crop: const Rect.fromLTWH(.5, 0, .5, 1),
      );
      expect(await _centrePixel(left), 0xFF0000FF);
      expect(await _centrePixel(right), 0x0000FFFF);
    });
  });

  Future<Rect?> open(WidgetTester tester, Future<void> Function() act) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final image = (await tester.runAsync(() async {
      return decodeAvatarSource(await _twoColours(400, 200));
    }))!;
    Rect? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await Navigator.of(context)
                .push<Rect>(
                  MaterialPageRoute(
                    builder: (_) => AvatarCropPage(image: image),
                  ),
                ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await act();
    await tester.tap(find.text('ใช้รูปนี้'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('starts centred on the middle of the photo', (tester) async {
    final crop = await open(tester, () async {});
    expect(crop!.left, closeTo(.25, .01));
    expect(crop.top, closeTo(0, .01));
    expect(crop.width, closeTo(.5, .01));
    expect(crop.height, closeTo(1, .01));
  });

  testWidgets('dragging the photo moves the crop', (tester) async {
    final crop = await open(
      tester,
      () => tester.drag(find.byType(InteractiveViewer), const Offset(120, 0)),
    );
    // Photo moved right, so the frame now sits further left on it.
    expect(crop!.left, lessThan(.18));
    expect(crop.width, closeTo(.5, .01));
  });
}
