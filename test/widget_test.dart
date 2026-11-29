import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('shows welcome page and opens login page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MyApp(firebaseReady: Future<void>.value()));

    expect(find.text('Career Guide - Your AI\nCoach'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('ยินดีต้อนรับกลับ'), findsOneWidget);
  });
}
