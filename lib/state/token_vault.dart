import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:path_provider/path_provider.dart';

/// The remembered bot token, kept on this phone only and encrypted with a
/// password the learner chooses. The password is never stored: without it the
/// file cannot be read.
class TokenVault {
  TokenVault({Future<Directory> Function()? folder, this.rounds = 120000})
    : _folder = folder ?? getApplicationSupportDirectory;

  static const minPassword = 6;

  final Future<Directory> Function() _folder;
  final int rounds;
  final _cipher = AesGcm.with256bits();

  Future<File> get _file async =>
      File('${(await _folder()).path}/bot_token.json');

  Future<bool> exists() async {
    try {
      return await (await _file).exists();
    } catch (_) {
      return false;
    }
  }

  Future<SecretKey> _key(String password, List<int> salt) => Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: rounds,
    bits: 256,
  ).deriveKeyFromPassword(password: password, nonce: salt);

  Future<void> save(String token, String password) async {
    final random = Random.secure();
    final salt = List.generate(16, (_) => random.nextInt(256));
    final box = await _cipher.encrypt(
      utf8.encode(token),
      secretKey: await _key(password, salt),
    );
    await (await _file).writeAsString(
      jsonEncode({
        'salt': base64Encode(salt),
        'box': base64Encode(box.concatenation()),
      }),
    );
  }

  /// The token, or null when the password is wrong or nothing is saved.
  Future<String?> read(String password) async {
    try {
      final data = jsonDecode(await (await _file).readAsString()) as Map;
      final box = SecretBox.fromConcatenation(
        base64Decode(data['box'] as String),
        nonceLength: _cipher.nonceLength,
        macLength: _cipher.macAlgorithm.macLength,
      );
      final key = await _key(password, base64Decode(data['salt'] as String));
      return utf8.decode(await _cipher.decrypt(box, secretKey: key));
    } catch (_) {
      return null;
    }
  }

  Future<void> delete() async {
    try {
      await (await _file).delete();
    } catch (_) {
      // Nothing was saved.
    }
  }
}

/// Replaceable in tests.
TokenVault tokenVault = TokenVault();
