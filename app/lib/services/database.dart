import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseMethods {
  final FirebaseFirestore db = FirebaseFirestore.instance;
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

  Future<void> addUserUploadItem(
    String uid,
    Map<String, dynamic> itemInfoMap,
    String itemId,
  ) async {
    await db
        .collection("users")
        .doc(uid)
        .collection("items")
        .doc(itemId)
        .set(itemInfoMap);
  }

  Future<void> addAdminItems(
    Map<String, dynamic> itemInfoMap,
    String itemId,
  ) async {
    await db.collection("requests").doc(itemId).set(itemInfoMap);
  }

  Future<Map<String, dynamic>?> getUser(String uid) async {
    final snapshot = await db.collection("users").doc(uid).get();
    return snapshot.data();
  }

  Future<void> updateRequestStatus({
    required String itemId,
    required String userId,
    required String status,
  }) async {
    final batch = db.batch();
    batch.update(db.collection("requests").doc(itemId), {"status": status});
    batch.set(
      db.collection("users").doc(userId).collection("items").doc(itemId),
      {"status": status},
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getAllRequests() {
    return db
        .collection("requests")
        .orderBy("createdAt", descending: true)
        .snapshots();
  }
}
