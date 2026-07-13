import 'package:cloud_firestore/cloud_firestore.dart';

class ProjectAnalyticsService {
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;

  static Future<void> initProjectAnalytics(String projectId) async {
    await firestore.collection("project_analytics").doc(projectId).set({
      "id": projectId,
      "projectId": projectId,
      "views": 0,
      "bidsCount": 0,
      "lastViewedAt": null,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  static Future<void> incrementViews(String projectId) async {
    await firestore.collection("project_analytics").doc(projectId).update({
      "views": FieldValue.increment(1),
      "lastViewedAt": FieldValue.serverTimestamp(),
    });
  }

  static Future<void> incrementBids(String projectId) async {
    await firestore.collection("project_analytics").doc(projectId).update({
      "bidsCount": FieldValue.increment(1),
    });
  }
}