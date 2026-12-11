import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:path_provider/path_provider.dart';

/// Remembered bot tokens, kept on this phone only. Each is encrypted with the
/// one password the learner chooses, which is not stored in this file. Only the
/// names can be read without it.
class TokenVault {
  TokenVault({Future<Directory> Function()? folder, this.rounds = 120000})
    : _folder = folder ?? getApplicationSupportDirectory;

  static const minPassword = 6;
  static const maxTokens = 10;

  final Future<Directory> Function() _folder;
  final int rounds;
  final _cipher = AesGcm.with256bits();

  Future<File> get _file async =>
      File('${(await _folder()).path}/bot_tokens.json');

  Future<Map<String, dynamic>> _items() async {
    try {
      final data = jsonDecode(await (await _file).readAsString()) as Map;
      return data.cast<String, dynamic>();
    } catch (_) {
      return {};
    }
  }

  Future<List<String>> names() async => (await _items()).keys.toList();

  Future<SecretKey> _key(String password, List<int> salt) => Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: rounds,
    bits: 256,
  ).deriveKeyFromPassword(password: password, nonce: salt);

  Future<String?> _open(Object? item, String password) async {
    try {
      final map = item as Map;
      final box = SecretBox.fromConcatenation(
        base64Decode(map['box'] as String),
        nonceLength: _cipher.nonceLength,
        macLength: _cipher.macAlgorithm.macLength,
      );
      final key = await _key(password, base64Decode(map['salt'] as String));
      return utf8.decode(await _cipher.decrypt(box, secretKey: key));
    } catch (_) {
      return null;
    }
  }

  /// Whether [password] is the one the saved tokens use.
  Future<bool> check(String password) async {
    final items = await _items();
    return items.isEmpty || await _open(items.values.first, password) != null;
  }

  /// Saves or replaces [name]. False on a different password or a full list.
  Future<bool> add(String name, String token, String password) async {
    final items = await _items();
    if (!items.containsKey(name) && items.length >= maxTokens) return false;
    if (!await check(password)) return false;
    final random = Random.secure();
    final salt = List.generate(16, (_) => random.nextInt(256));
    final box = await _cipher.encrypt(
      utf8.encode(token),
      secretKey: await _key(password, salt),
    );
    items[name] = {
      'salt': base64Encode(salt),
      'box': base64Encode(box.concatenation()),
    };
    await (await _file).writeAsString(jsonEncode(items));
    return true;
  }

  /// The token, or null when the password is wrong or the name is unknown.
  Future<String?> read(String name, String password) async =>
      _open((await _items())[name], password);

  Future<void> remove(String name) async {
    final items = await _items()
      ..remove(name);
    if (items.isEmpty) return clear();
    await (await _file).writeAsString(jsonEncode(items));
  }

  Future<void> clear() async {
    try {
      await (await _file).delete();
    } catch (_) {
      // Nothing was saved.
    }
  }
}

/// Replaceable in tests.
TokenVault tokenVault = TokenVault();
