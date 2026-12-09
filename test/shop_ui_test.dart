import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/courses.dart';
import 'package:razybot/data/shop.dart';
import 'package:razybot/pages/certificate_page.dart';
import 'package:razybot/pages/profile_page.dart';
import 'package:razybot/pages/rewards_page.dart';
import 'package:razybot/pages/shop_page.dart';
import 'package:razybot/state/progress.dart';

Widget app(LearnerProgress p, Widget home) => ProgressScope(
  progress: p,
  child: MaterialApp(home: Scaffold(body: home)),
);

LearnerProgress withCoins() {
  final p = LearnerProgress();
  for (final l in pythonCourse.lessons.take(6)) {
    p.completeLesson(pythonCourse, l, mistakes: 0);
  }
  return p;
}

void main() {
  void tall(WidgetTester t) {
    t.view.physicalSize = const Size(400, 2600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  testWidgets('the shop buys, equips and shows the frame on the profile', (
    tester,
  ) async {
    tall(tester);
    final p = withCoins();
    await tester.pumpWidget(app(p, const ShopPage()));
    expect(find.text('เหรียญ ${p.coins}'), findsOneWidget);
    // The rainbow frame is too dear for the balance.
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'ไม่พอ').first,
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'ซื้อ').first);
    await tester.pump();
    expect(p.owns('frame-gold'), isTrue);
    expect(p.equipped(ShopKind.frame)!.id, 'frame-gold');
    expect(find.text('กำลังใช้'), findsOneWidget);
    await tester.tap(find.text('ถอด'));
    await tester.pump();
    expect(p.equipped(ShopKind.frame), isNull);

    p.equip(shopItem('frame-gold')!);
    await tester.pumpWidget(app(p, const ProfilePage()));
    expect(find.byKey(const ValueKey('avatar-frame')), findsOneWidget);
    expect(find.textContaining('มือใหม่'), findsOneWidget);
  });

  testWidgets('rewards: secret badges hide, certificate locked then open', (
    tester,
  ) async {
    tall(tester);
    final p = LearnerProgress();
    await tester.pumpWidget(app(p, const RewardsPage()));
    await tester.drag(find.byType(ListView), const Offset(0, -1800));
    await tester.pump();
    expect(find.text('???'), findsWidgets);
    expect(find.text('นกฮูกเที่ยงคืน'), findsNothing);
    expect(find.textContaining('เรียนให้ครบ'), findsWidgets);

    for (final c in courses) {
      for (final l in c.lessons) {
        p.completeLesson(c, l, mistakes: 1);
      }
    }
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 3000));
    await tester.pump();
    expect(find.text('จบคอร์สแล้ว ดูและแชร์ใบประกาศ'), findsWidgets);
  });

  testWidgets('the certificate shows the name and shares a picture', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    List<int>? shared;
    String? sharedText;
    await tester.pumpWidget(
      MaterialApp(
        home: CertificatePage(
          course: pythonCourse,
          name: 'สมชาย',
          date: DateTime(2026, 12, 9),
          share: (png, text) async {
            shared = png;
            sharedText = text;
          },
        ),
      ),
    );
    expect(find.text('สมชาย'), findsOneWidget);
    expect(find.textContaining('9 ธันวาคม 2569'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('แชร์เป็นรูปภาพ'));
      for (var i = 0; i < 40 && shared == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
      }
    });
    expect(shared, isNotNull);
    expect(shared!.take(4), [0x89, 0x50, 0x4E, 0x47]);
    expect(sharedText, contains('Python'));
  });
}
