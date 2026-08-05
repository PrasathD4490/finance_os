import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'mpin_service.dart';

class AuthService extends ChangeNotifier {
  AuthService._() {
    _auth.userChanges().listen((user) {
      _syncCachedName(user);
      notifyListeners();
    });
  }

  static final AuthService instance = AuthService._();

  /// Convenience factory used by older call sites.
  factory AuthService() => instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  String? _cachedDisplayName;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  void _syncCachedName(User? user) {
    final display = user?.displayName?.trim();
    if (display != null && display.isNotEmpty) {
      _cachedDisplayName = display;
    }
  }

  /// Friendly name for greetings: displayName → cache → email local-part → fallback.
  String get greetingName {
    final user = currentUser;
    final display = user?.displayName?.trim();
    if (display != null && display.isNotEmpty) return display;
    if (_cachedDisplayName != null && _cachedDisplayName!.isNotEmpty) {
      return _cachedDisplayName!;
    }

    final email = user?.email?.trim();
    if (email != null && email.contains('@')) {
      final local = email.split('@').first;
      if (local.isNotEmpty) {
        return local[0].toUpperCase() + local.substring(1);
      }
    }
    return 'there';
  }

  Future<UserCredential> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final name = displayName?.trim();
    if (name != null && name.isNotEmpty) {
      await cred.user?.updateDisplayName(name);
      await cred.user?.reload();
      _cachedDisplayName = name;
    }
    notifyListeners();
    return cred;
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user?.reload();
    _syncCachedName(_auth.currentUser);
    notifyListeners();
    return cred;
  }

  Future<void> updateDisplayName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw Exception('Enter your name.');
    }
    final user = currentUser;
    if (user == null) {
      throw Exception('Please sign in first.');
    }
    await user.updateDisplayName(trimmed);
    await user.reload();
    _cachedDisplayName = trimmed;
    notifyListeners();
  }

  Future<void> logout() async {
    MpinService.instance.lock();
    _cachedDisplayName = null;
    await _auth.signOut();
    notifyListeners();
  }

  Future<void> resetPassword(String email) {
    return _auth.sendPasswordResetEmail(
      email: email,
    );
  }
}
