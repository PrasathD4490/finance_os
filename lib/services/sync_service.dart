import 'package:firebase_auth/firebase_auth.dart';

class SyncService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool get isLoggedIn =>
      _auth.currentUser != null;

  Future<void> syncAll() async {
    if (!isLoggedIn) return;

    // Firestore download/upload logic
    // will be implemented next.
  }
}