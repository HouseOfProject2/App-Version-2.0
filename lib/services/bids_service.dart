
import 'package:cloud_firestore/cloud_firestore.dart';

class BidsService {
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;

  static Future<String> sendBid({
    required String projectId,
    required String projectTitle,
    required String explorerId,
    required String talentId,
    required int amount,
    required String message,
  }) async {

    // ================= CREATE BID REF =================
    final bidDoc = firestore.collection("bids").doc();

    // ================= CHECK EXISTING CONVERSATION =================
    final existing = await firestore
        .collection("conversations")
        .where("projectId", isEqualTo: projectId)
        .where("explorerId", isEqualTo: explorerId)
        .where("talentId", isEqualTo: talentId)
        .limit(1)
        .get();

    DocumentReference convoDoc;

    if (existing.docs.isNotEmpty) {

      // ✅ USE EXISTING CONVERSATION
      convoDoc = existing.docs.first.reference;

      await convoDoc.update({
        "lastMessage": message,
        "lastMessageTime": FieldValue.serverTimestamp(),
        "lastSenderId": talentId,
        "unreadCountExplorer": FieldValue.increment(1),
      });

    } else {

      // ================= CREATE NEW CONVERSATION =================
      convoDoc = firestore.collection("conversations").doc();

      await convoDoc.set({
        "id": convoDoc.id,
        "projectId": projectId,
        "projectTitle": projectTitle,
        "bidId": bidDoc.id,
        "explorerId": explorerId,
        "talentId": talentId,
        "participants": [explorerId, talentId],

        "lastMessage": message,
        "lastMessageTime": FieldValue.serverTimestamp(),
        "lastSenderId": talentId,

        "createdAt": FieldValue.serverTimestamp(),

        "unreadCountExplorer": 1,
        "unreadCountTalent": 0,

        "isArchivedByExplorer": false,
        "isArchivedByTalent": false,
        "isDeletedByExplorer": false,
        "isDeletedByTalent": false,

        // 🔥 FUTURE SAFE FLAGS
        "important": false,
      });
    }

    // ================= CREATE BID =================
    await bidDoc.set({
      "id": bidDoc.id,
      "projectId": projectId,
      "projectTitle": projectTitle,
      "talentId": talentId,
      "explorerId": explorerId,
      "conversationId": convoDoc.id,
      "amount": amount,
      "message": message,
      "status": "pending",
      "createdAt": FieldValue.serverTimestamp(),
      "updatedAt": FieldValue.serverTimestamp(),
      "isViewedByExplorer": false,
      "isRejected": false,
    });

    // ================= FIRST MESSAGE =================
    final messageDoc = firestore.collection("messages").doc();

    await messageDoc.set({
      "id": messageDoc.id,
      "conversationId": convoDoc.id,
      "senderId": talentId,
      "receiverId": explorerId,
      "message": message,
      "type": "offer",
      "amount": amount,
      "createdAt": FieldValue.serverTimestamp(),
      "isSeen": false,
      "seenAt": null,
    });

    // ================= UPDATE PROJECT =================
    await firestore.collection("projects").doc(projectId).update({
      "totalBids": FieldValue.increment(1),
      "updatedAt": FieldValue.serverTimestamp(),
    });

    // ================= ANALYTICS =================
    await firestore.collection("project_analytics").doc(projectId).set({
      "id": projectId,
      "totalBids": FieldValue.increment(1),
      "totalChatsStarted": FieldValue.increment(1),
      "lastActivityAt": FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return bidDoc.id;
  }
}