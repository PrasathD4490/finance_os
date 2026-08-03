import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Local MPIN unlock gate after Firebase auth.
/// Does not replace email/password — it unlocks the vault on this device.
class MpinService extends ChangeNotifier {
  MpinService._();

  static final MpinService instance = MpinService._();

  static const _boxName = 'theme';
  static const _hashKey = 'mpin_hash';
  static const _saltKey = 'mpin_salt';
  static const _enabledKey = 'mpin_enabled';

  bool _unlocked = false;

  bool get isUnlocked => _unlocked;

  bool get isEnabled {
    if (!_boxOpen) return false;
    return Hive.box(_boxName).get(_enabledKey, defaultValue: false) as bool;
  }

  bool get hasMpin {
    if (!_boxOpen) return false;
    final hash = Hive.box(_boxName).get(_hashKey);
    return hash is String && hash.isNotEmpty;
  }

  bool get _boxOpen => Hive.isBoxOpen(_boxName);

  bool get needsUnlock => isEnabled && hasMpin && !_unlocked;

  void lock() {
    if (!_unlocked) return;
    _unlocked = false;
    notifyListeners();
  }

  void unlockSession() {
    if (_unlocked) return;
    _unlocked = true;
    notifyListeners();
  }

  Future<void> setMpin(String pin) async {
    _validatePin(pin);
    if (!_boxOpen) {
      throw Exception('Secure storage is not ready.');
    }

    final box = Hive.box(_boxName);
    final salt = _randomSalt();
    final hash = _hash(pin, salt);

    await box.put(_saltKey, salt);
    await box.put(_hashKey, hash);
    await box.put(_enabledKey, true);
    _unlocked = true;
    notifyListeners();
  }

  Future<void> changeMpin({
    required String currentPin,
    required String newPin,
  }) async {
    if (!verify(currentPin)) {
      throw Exception('Current MPIN is incorrect.');
    }
    await setMpin(newPin);
  }

  Future<void> disable(String pin) async {
    if (!verify(pin)) {
      throw Exception('MPIN is incorrect.');
    }
    if (!_boxOpen) return;
    final box = Hive.box(_boxName);
    await box.delete(_hashKey);
    await box.delete(_saltKey);
    await box.put(_enabledKey, false);
    _unlocked = true;
    notifyListeners();
  }

  bool verify(String pin) {
    if (!_boxOpen || !hasMpin) return false;
    final box = Hive.box(_boxName);
    final salt = box.get(_saltKey) as String? ?? '';
    final stored = box.get(_hashKey) as String? ?? '';
    return stored == _hash(pin, salt);
  }

  bool tryUnlock(String pin) {
    if (!verify(pin)) return false;
    unlockSession();
    return true;
  }

  void _validatePin(String pin) {
    if (!RegExp(r'^\d{4}$').hasMatch(pin)) {
      throw Exception('MPIN must be exactly 4 digits.');
    }
  }

  String _randomSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hash(String pin, String salt) {
    final bytes = utf8.encode('$salt::$pin::finance_os');
    return sha256.convert(bytes).toString();
  }
}
