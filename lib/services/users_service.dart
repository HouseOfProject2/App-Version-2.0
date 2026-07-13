import 'package:cloud_firestore/cloud_firestore.dart';

class UsersService {
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;

  static Future<void> createUser({
    required String userId,
    required String email,
    required String role,
  }) async {

    await firestore.collection("users").doc(userId).set({
      "id": userId,
      "email": email,
      "username": "",
      "roles": [role],
      "activeRole": role,
      "bio": "",
      "skills": [],
      "languages": [],
      "portfolio": [],
      "profileImage": "",
      "compassionScore": 0,
      "totalReviews": 0,

      // ✅ NEW (FOLLOW SYSTEM)
      "following": [],
      "followers": [],

      "createdAt": FieldValue.serverTimestamp(),
      "lastLoginAt": FieldValue.serverTimestamp(),
      "lastActiveAt": FieldValue.serverTimestamp(),

      "isOnline": true,
      "isOnlineVisible": true,

      "device": "mobile",
      "appVersion": "1.0.0",
    });
  }

  static Future<DocumentSnapshot> getUser(String userId) {
    return firestore.collection("users").doc(userId).get();
  }

  static Future<void> updateLastActive(String userId) async {
    await firestore.collection("users").doc(userId).update({
      "lastActiveAt": FieldValue.serverTimestamp(),
      "isOnline": true,
    });
  }

  static Future<void> setOffline(String userId) async {
    await firestore.collection("users").doc(userId).update({
      "isOnline": false,
      "lastActiveAt": FieldValue.serverTimestamp(),
    });
  }

  static Future<void> toggleOnlineVisibility({
    required String userId,
    required bool isVisible,
  }) async {
    await firestore.collection("users").doc(userId).update({
      "isOnlineVisible": isVisible,
    });
  }

  static Stream<DocumentSnapshot> streamUser(String userId) {
    return firestore.collection("users").doc(userId).snapshots();
  }

  // ================= FOLLOW SYSTEM =================

  static Future<void> toggleFollow({
    required String currentUserId,
    required String explorerId,
  }) async {

    final userRef = firestore.collection("users");

    final currentUserDoc = await userRef.doc(currentUserId).get();
    final explorerDoc = await userRef.doc(explorerId).get();

    List following = currentUserDoc.data()?["following"] ?? [];
    List followers = explorerDoc.data()?["followers"] ?? [];

    if (following.contains(explorerId)) {
      following.remove(explorerId);
      followers.remove(currentUserId);
    } else {
      if (following.length >= 10) return;
      following.add(explorerId);
      followers.add(currentUserId);
    }

    await userRef.doc(currentUserId).set({
      "following": following,
    }, SetOptions(merge: true));

    await userRef.doc(explorerId).set({
      "followers": followers,
    }, SetOptions(merge: true));
  }
}