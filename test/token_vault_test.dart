import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/state/token_vault.dart';

void main() {
  test('the token is encrypted and needs the password', () async {
    final dir = Directory.systemTemp.createTempSync('vault');
    addTearDown(() => dir.deleteSync(recursive: true));
    final vault = TokenVault(folder: () async => dir, rounds: 10);

    expect(await vault.exists(), isFalse);
    await vault.save('secret-token', 'hunter22');
    final stored = dir.listSync().whereType<File>().single.readAsStringSync();
    expect(stored, isNot(contains('secret-token')));
    expect(stored, isNot(contains('hunter22')));
    expect(await vault.read('wrong-pass'), isNull);
    expect(await vault.read('hunter22'), 'secret-token');
    await vault.delete();
    expect(await vault.exists(), isFalse);
  });
}
