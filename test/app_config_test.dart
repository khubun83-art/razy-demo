import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/state/app_config.dart';

void main() {
  test('unsafe or missing settings fall back', () {
    final config = AppConfig.fromMap({
      'communityTh': 'javascript:alert(1)',
      'devPrice': '99 บาท',
      'welcomeBonus': 9999,
    });
    expect(config.communityTh, const AppConfig().communityTh);
    expect(config.devPrice, '99 บาท');
    expect(config.welcomeBonus, 500);
  });
}
