import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/courses.dart';
import 'package:razybot/state/progress.dart';
import 'package:razybot/widgets/lesson_path.dart';

void main() {
  testWidgets('the jump button scrolls to the current lesson', (tester) async {
    final p = LearnerProgress();
    for (final l in pythonCourse.lessons.take(12)) {
      p.completeLesson(pythonCourse, l, mistakes: 0);
    }
    await tester.pumpWidget(
      ProgressScope(
        progress: p,
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: LessonPath(course: pythonCourse),
            ),
          ),
        ),
      ),
    );
    final current = find.byKey(
      ValueKey('lesson-${pythonCourse.lessons[12].id}'),
    );
    expect(tester.getTopLeft(current).dy, greaterThan(600));
    await tester.tap(find.text('ไปที่บทของฉัน'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(current).dy, inInclusiveRange(0, 600));
  });
}
