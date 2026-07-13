import 'package:cloud_firestore/cloud_firestore.dart';

class ConversationsService {
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;

  static Future<String> createConversation({
    required String projectId,
    required String projectTitle,
    required String bidId,
    required String explorerId,
    required String talentId,
  }) async {

    final doc = firestore.collection("conversations").doc();

    await doc.set({
      "id": doc.id,
      "projectId": projectId,
      "projectTitle": projectTitle,
      "bidId": bidId,
      "explorerId": explorerId,
      "talentId": talentId,
      "participants": [explorerId, talentId],
      "lastMessage": "",
      "lastMessageTime": FieldValue.serverTimestamp(),
      "createdAt": FieldValue.serverTimestamp(),
      "unreadCountExplorer": 0,
      "unreadCountTalent": 0,
      "isArchivedByExplorer": false,
      "isArchivedByTalent": false,
      "isDeletedByExplorer": false,
      "isDeletedByTalent": false,
    });

    return doc.id;
  }
}