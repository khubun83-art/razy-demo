import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/discord_docs.dart';
import 'package:flutter_application_1/pages/docs_page.dart';
import 'package:flutter_application_1/state/progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('every document category opens on a small phone', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProgressScope(
        progress: LearnerProgress(),
        child: const MaterialApp(home: DocsPage()),
      ),
    );

    for (final category in discordDocs) {
      final tile = find.text(category.subtitle);
      await tester.scrollUntilVisible(tile, 200);
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pumpAndSettle();
      for (var i = 0; i < category.sections.length; i++) {
        expect(find.text(category.sections[i].title), findsOneWidget);
        expect(tester.takeException(), isNull);
        final last = i == category.sections.length - 1;
        await tester.tap(find.text(last ? 'อ่านจบแล้ว' : 'ต่อไป'));
        await tester.pumpAndSettle();
      }
      await tester.pumpAndSettle();
    }
  });
}
