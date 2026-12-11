import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/pages/terms_page.dart';
import 'package:razybot/state/progress.dart';

void main() {
  test('the language picked on the first screen survives sign-in', () async {
    final store = MemoryProgressStore();
    await store.save({'language': 'th'});
    final progress = LearnerProgress()..setLanguage('en');
    await progress.useStore(store);
    expect(progress.language, 'en');
    expect((await store.load())?['language'], 'en');
  });

  testWidgets('the terms follow the language', (tester) async {
    await tester.pumpWidget(
      ProgressScope(
        progress: LearnerProgress()..setLanguage('en'),
        child: MaterialApp(home: TermsPage(onAccept: () {})),
      ),
    );
    expect(find.text('Terms of use'), findsOneWidget);
    expect(find.textContaining('1. The app keeps'), findsOneWidget);
  });
}
