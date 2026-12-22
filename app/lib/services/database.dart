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
    required int pts
  }) async {
    final batch = db.batch();
    batch.update(db.collection("requests").doc(itemId), {"status": status});
    batch.set(
      db.collection("users").doc(userId).collection("items").doc(itemId),
      {"status": status,
        if (status == 'approved') "pointsEarned": pts,
      },
      SetOptions(merge: true),
    );
    if (status == 'approved') {
      batch.update(db.collection("users").doc(userId), {
        "points": FieldValue.increment(pts),
      });
    }
    await batch.commit();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getPendingRequests() {
    return db
        .collection("requests")
        .where("status", isEqualTo: "pending")
        .orderBy("createdAt", descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getUserPendingRequest(
    String uId,
  ) {
    return db
        .collection("users")
        .doc(uId)
        .collection("items")
        .where("status", isEqualTo: "pending")
        .orderBy("createdAt", descending: true)
        .snapshots();
  }

  Stream<int> userPointsStream(String uId)  {
    return db.collection("users").doc(uId).snapshots().map((snap){
      final points=snap.data()?['points'];
      if (points is num) return points.toInt();
      return int.tryParse(points?.toString()??'')?? 0;
    });
  }
  Stream<QuerySnapshot<Map<String, dynamic>>> getPointsHistory(String uid) {
  return db
      .collection("users")
      .doc(uid)
      .collection("items")
      .where("status", isEqualTo: "approved")
      .orderBy("createdAt", descending: true)
      .snapshots();
}

  Future<void> deleteUserData(String uid) async {
    final items = await db
        .collection("users")
        .doc(uid)
        .collection("items")
        .get();

    final batch = db.batch();
    for (final doc in items.docs) {
      batch.delete(doc.reference);
      batch.delete(db.collection("requests").doc(doc.id));
    }
    batch.delete(db.collection("users").doc(uid));
    await batch.commit();
  }
}
