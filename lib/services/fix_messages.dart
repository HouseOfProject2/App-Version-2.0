import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> fixMessages() async {
  final firestore = FirebaseFirestore.instance;

  final snapshot = await firestore.collection('messages').get();

  for (var doc in snapshot.docs) {
    final data = doc.data();

    await doc.reference.update({
      "type": data["type"] ?? "text",
      "amount": data["amount"] ?? null,
      "createdAt": data["createdAt"] ?? FieldValue.serverTimestamp(),
      "isSeen": data["isSeen"] ?? false,
      "message": data["message"] ?? "",
      "senderId": data["senderId"] ?? "",
      "receiverId": data["receiverId"] ?? "",
      "conversationId": data["conversationId"] ?? "",
    });
  }

  print("✅ ALL MESSAGES FIXED");
}