import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/pages/lessons_page.dart';
import 'package:razybot/state/progress.dart';
import 'package:razybot/widgets/lesson_path.dart';

void main() {
  testWidgets('searching shows matching lessons instead of the path', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProgressScope(
        progress: LearnerProgress(),
        child: const MaterialApp(home: Scaffold(body: LessonsPage())),
      ),
    );
    final box = find.byKey(const ValueKey('lesson-search'));
    await tester.enterText(box, 'sqlite');
    await tester.pump();
    expect(find.byType(LessonPath), findsNothing);
    expect(find.text('ฐานข้อมูล SQLite'), findsOneWidget);
    await tester.enterText(box, 'zzzz');
    await tester.pump();
    expect(find.text('ไม่พบบทเรียน'), findsOneWidget);
    await tester.tap(find.byTooltip('ล้าง'));
    await tester.pump();
    expect(find.byType(LessonPath), findsOneWidget);
  });
}
