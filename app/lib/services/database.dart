import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseMethods {
  final FirebaseFirestore db=FirebaseFirestore.instance;
    Future<void> createUserIfNotExists(
    String uid,
    Map<String, dynamic> userInfoMap,
  ) async {
    final ref = db.collection("users").doc(uid);
    final snapshot = await ref.get();
    if (!snapshot.exists) {
      await ref.set(userInfoMap);
    }
  }
    Future<Map<String, dynamic>?> getUser(String uid) async {
    final snapshot = await db.collection("users").doc(uid).get();
    return snapshot.data();
  }
}