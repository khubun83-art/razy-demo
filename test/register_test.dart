import 'package:flutter_application_1/pages/register_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a taken email tells the learner how to get in', () {
    final text = registerError('email-already-in-use');
    expect(text, contains('Google'));
    expect(text, contains('ลืมรหัสผ่าน'));
    expect(registerError('network-request-failed'), contains('network'));
  });
}
