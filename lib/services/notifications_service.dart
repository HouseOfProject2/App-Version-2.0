import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationsService {
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;

  static Future<void> createNotification({
    required String userId,
    required String type,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {

    final doc = firestore.collection("notifications").doc();

    await doc.set({
      "id": doc.id,
      "userId": userId,
      "type": type, // bid, message, system
      "title": title,
      "body": body,
      "data": data ?? {},
      "isRead": false,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  static Future<void> markAsRead(String notificationId) async {
    await firestore.collection("notifications").doc(notificationId).update({
      "isRead": true,
    });
  }
}