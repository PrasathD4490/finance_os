import 'package:firebase_auth/firebase_auth.dart';

import 'mpin_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges =>
      _auth.authStateChanges();

  Future<UserCredential> signUp({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> logout() async {
    MpinService.instance.lock();
    await _auth.signOut();
  }


  Future<void> resetPassword(String email) {
    return _auth.sendPasswordResetEmail(
      email: email,
    );
  }
}