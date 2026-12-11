import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

/// Opening the saved tokens with a fingerprint. The password is kept in the
/// Android keystore and only handed back after a successful scan.
class Fingerprint {
  static const _key = 'token_password';
  static const _store = FlutterSecureStorage();

  final _auth = LocalAuthentication();

  Future<bool> available() async {
    try {
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> enabled() async {
    try {
      return await _store.containsKey(key: _key);
    } catch (_) {
      return false;
    }
  }

  Future<bool> _scan() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'ยืนยันตัวตนเพื่อใช้ Token ของบอท',
        biometricOnly: true,
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> enable(String password) async {
    if (!await _scan()) return false;
    try {
      await _store.write(key: _key, value: password);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// The password after a scan, or null when refused or not switched on.
  Future<String?> password() async {
    if (!await enabled() || !await _scan()) return null;
    try {
      return await _store.read(key: _key);
    } catch (_) {
      return null;
    }
  }

  Future<void> disable() async {
    try {
      await _store.delete(key: _key);
    } catch (_) {
      // Nothing was stored.
    }
  }
}

/// Replaceable in tests.
Fingerprint fingerprint = Fingerprint();
