import 'package:cloud_firestore/cloud_firestore.dart';

class MessagesService {
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // ================= SEND MESSAGE =================
  static Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String receiverId,
    required String message,
    String type = "text",
    int? amount,
  }) async {

    final messageDoc = firestore.collection("messages").doc();

    await messageDoc.set({
      "id": messageDoc.id,
      "conversationId": conversationId,
      "senderId": senderId,
      "receiverId": receiverId,
      "message": message,
      "type": type,
      "amount": amount,
      "createdAt": FieldValue.serverTimestamp(),
      "isSeen": false,
      "seenAt": null,
    });

    final convoRef = firestore.collection("conversations").doc(conversationId);
    final convoSnap = await convoRef.get();

    if (!convoSnap.exists) return;

    final data = convoSnap.data() as Map<String, dynamic>;

    final explorerId = data["explorerId"] ?? "";

    int unreadExplorer = data["unreadCountExplorer"] ?? 0;
    int unreadTalent = data["unreadCountTalent"] ?? 0;

    if (senderId == explorerId) {
      unreadTalent++;
    } else {
      unreadExplorer++;
    }

    await convoRef.update({
      "lastMessage": message,
      "lastMessageTime": FieldValue.serverTimestamp(),
      "lastSenderId": senderId, // ✅ CRITICAL (UI prefix fix)
      "unreadCountExplorer": unreadExplorer,
      "unreadCountTalent": unreadTalent,
    });
  }

  // ================= MARK AS SEEN =================
  static Future<void> markMessagesAsSeen({
    required String conversationId,
    required String currentUserId,
  }) async {

    final convoRef = firestore.collection("conversations").doc(conversationId);
    final convoSnap = await convoRef.get();

    if (!convoSnap.exists) return;

    final data = convoSnap.data() as Map<String, dynamic>;

    final explorerId = data["explorerId"] ?? "";

    if (currentUserId == explorerId) {
      await convoRef.update({
        "unreadCountExplorer": 0,
      });
    } else {
      await convoRef.update({
        "unreadCountTalent": 0,
      });
    }

    final query = await firestore
        .collection("messages")
        .where("conversationId", isEqualTo: conversationId)
        .where("receiverId", isEqualTo: currentUserId)
        .where("isSeen", isEqualTo: false)
        .get();

    for (var doc in query.docs) {
      await doc.reference.update({
        "isSeen": true,
        "seenAt": FieldValue.serverTimestamp(),
      });
    }
  }
}