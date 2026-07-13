import 'package:cloud_firestore/cloud_firestore.dart';

class UserStatsService {
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;

  static Future<void> createUserStats(String userId) async {
    await firestore.collection("user_stats").doc(userId).set({
      "id": userId,
      "userId": userId,
      "totalProjects": 0,
      "totalBids": 0,
      "totalEarnings": 0,
      "totalSpent": 0,
      "activeChats": 0,
      "completedProjects": 0,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  static Future<void> incrementBids(String userId) async {
    await firestore.collection("user_stats").doc(userId).update({
      "totalBids": FieldValue.increment(1),
    });
  }

  static Future<void> incrementProjects(String userId) async {
    await firestore.collection("user_stats").doc(userId).update({
      "totalProjects": FieldValue.increment(1),
    });
  }
}