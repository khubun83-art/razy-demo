import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/pages/rewards_page.dart';
import 'package:razybot/state/progress.dart';

void main() {
  for (final scale in [1.0, 1.3]) {
    testWidgets('badges fit a narrow phone at text size $scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProgressScope(
          progress: LearnerProgress(),
          child: MaterialApp(
            theme: ThemeData(fontFamily: 'Sarabun'),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: const Scaffold(body: RewardsPage()),
          ),
        ),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -1500));
      await tester.pumpAndSettle();
      // An overflowing card would be reported as an exception.
      expect(tester.takeException(), isNull);
    });
  }
}
