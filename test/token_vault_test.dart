import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/state/token_vault.dart';

void main() {
  test('several tokens, all behind one password', () async {
    final dir = Directory.systemTemp.createTempSync('vault');
    addTearDown(() => dir.deleteSync(recursive: true));
    final vault = TokenVault(folder: () async => dir, rounds: 10);

    expect(await vault.names(), isEmpty);
    expect(await vault.add('one', 'secret-one', 'hunter22'), isTrue);
    expect(await vault.add('two', 'secret-two', 'other-pass'), isFalse);
    expect(await vault.add('two', 'secret-two', 'hunter22'), isTrue);
    expect(await vault.names(), ['one', 'two']);
    final stored = dir.listSync().whereType<File>().single.readAsStringSync();
    expect(stored, isNot(contains('secret-')));
    expect(stored, isNot(contains('hunter22')));
    expect(await vault.read('two', 'wrong-pass'), isNull);
    expect(await vault.read('two', 'hunter22'), 'secret-two');
    await vault.remove('one');
    expect(await vault.names(), ['two']);
    await vault.clear();
    expect(await vault.names(), isEmpty);
  });
}
