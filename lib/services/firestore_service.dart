import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  String get uid =>
      FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>>
      collection(String name) {
    return firestore
        .collection('users')
        .doc(uid)
        .collection(name);
  }

  Future<void> deleteDocument(
    String collectionName,
    String documentId,
  ) {
    return collection(collectionName)
        .doc(documentId)
        .delete();
  }
}