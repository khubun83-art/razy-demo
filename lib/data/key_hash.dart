import 'dart:convert';

import 'package:cryptography/cryptography.dart';

/// What the bot code holds instead of a developer's key.
Future<String> hashKey(String key) async => [
  for (final b in (await Sha256().hash(utf8.encode(key))).bytes)
    b.toRadixString(16).padLeft(2, '0'),
].join();
