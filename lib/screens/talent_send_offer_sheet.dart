import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TalentSendOfferSheet extends StatefulWidget {
  final String projectId;
  final int projectBudget;

  const TalentSendOfferSheet({
    super.key,
    required this.projectId,
    required this.projectBudget,
  });

  @override
  State<TalentSendOfferSheet> createState() =>
      _TalentSendOfferSheetState();
}

class _TalentSendOfferSheetState
    extends State<TalentSendOfferSheet> {

  final priceController = TextEditingController();
  final messageController = TextEditingController();

  bool isSubmitting = false;
  String projectTitle = "Loading...";

  int get maxAllowed => widget.projectBudget * 3;

  @override
  void initState() {
    super.initState();
    loadProject();
  }

  // ============================================================
  // 🔥 LOAD PROJECT TITLE
  // ============================================================

  Future<void> loadProject() async {
    final doc = await FirebaseFirestore.instance
        .collection("projects")
        .doc(widget.projectId)
        .get();

    if (doc.exists) {
      setState(() {
        projectTitle = doc.data()?["title"] ?? "Project";
      });
    }
  }

  // ============================================================
  // 🚀 SUBMIT OFFER (FULL SYSTEM - FIXED)
  // ============================================================

  Future<void> submit() async {

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final priceText = priceController.text.trim();
    final message = messageController.text.trim();

    final price = int.tryParse(priceText);

    if (price == null) {
      show("Enter valid number");
      return;
    }

    if (price <= 0) {
      show("Amount must be > ₹0");
      return;
    }

    if (price > maxAllowed) {
      show("Max ₹$maxAllowed allowed");
      return;
    }

    if (message.isEmpty) {
      show("Message required");
      return;
    }

    setState(() => isSubmitting = true);

    try {
      final firestore = FirebaseFirestore.instance;

      // ================= GET PROJECT =================
      final projectDoc = await firestore
          .collection("projects")
          .doc(widget.projectId)
          .get();

      final projectData = projectDoc.data();
      final explorerId = projectData?["userId"];
      final projectTitle = projectData?["title"] ?? "Project";

      // ================= GET TALENT USER =================
      final userDoc = await firestore
          .collection("users")
          .doc(user.uid)
          .get();

      final userData = userDoc.data();

      final talentName = userData?["username"] ?? "";
      final talentProfileImage = userData?["profileImage"] ?? "";

      // ================= CREATE IDS =================
      final bidRef = firestore.collection("bids").doc();
      final conversationRef = firestore.collection("conversations").doc();
      final messageRef = firestore.collection("messages").doc();

      // ================= CREATE BID =================
      await bidRef.set({
        "id": bidRef.id,
        "projectId": widget.projectId,
        "projectTitle": projectTitle,
        "talentId": user.uid,
        "explorerId": explorerId,
        "amount": price,
        "message": message,
        "status": "pending",
        "createdAt": FieldValue.serverTimestamp(),
        "updatedAt": FieldValue.serverTimestamp(),
        "isViewedByExplorer": false,
        "isRejected": false,

        // SNAPSHOT
        "talentName": talentName,
        "talentProfileImage": talentProfileImage,
      });

      // ================= CREATE CONVERSATION =================
      await conversationRef.set({
        "id": conversationRef.id,
        "projectId": widget.projectId,
        "projectTitle": projectTitle,
        "bidId": bidRef.id,

        "explorerId": explorerId,
        "talentId": user.uid,

        "participants": [explorerId, user.uid],

        "lastMessage": message,
        "lastMessageTime": FieldValue.serverTimestamp(),

        "createdAt": FieldValue.serverTimestamp(),

        "unreadCountExplorer": 1,
        "unreadCountTalent": 0,

        "isArchivedByExplorer": false,
        "isArchivedByTalent": false,
        "isDeletedByExplorer": false,
        "isDeletedByTalent": false,

        // SNAPSHOT
        "talentName": talentName,
        "talentProfileImage": talentProfileImage,
      });

      // ================= FIRST MESSAGE =================
      await messageRef.set({
        "id": messageRef.id,
        "conversationId": conversationRef.id,

        "senderId": user.uid,
        "receiverId": explorerId,

        "message": message,
        "type": "offer",

        "createdAt": FieldValue.serverTimestamp(),
        "isSeen": false,

        "amount": price,
        "projectId": widget.projectId,
        "bidId": bidRef.id,
      });

      // ================= UPDATE PROJECT =================
      await firestore.collection("projects").doc(widget.projectId).update({
        "totalBids": FieldValue.increment(1),
        "updatedAt": FieldValue.serverTimestamp(),
      });

      // ================= USER STATS =================
      await firestore.collection("user_stats").doc(user.uid).set({
        "totalBidsSent": FieldValue.increment(1),
      }, SetOptions(merge: true));

      // ================= PROJECT ANALYTICS =================
      await firestore.collection("project_analytics").doc(widget.projectId).set({
        "totalBids": FieldValue.increment(1),
        "totalChatsStarted": FieldValue.increment(1),
        "lastActivityAt": FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // ================= NOTIFICATION =================
      await firestore.collection("notifications").add({
        "userId": explorerId,
        "type": "new_bid",
        "message": "New offer received on $projectTitle",
        "projectId": widget.projectId,
        "bidId": bidRef.id,
        "conversationId": conversationRef.id,
        "seen": false,
        "createdAt": FieldValue.serverTimestamp(),
      });

      Navigator.pop(context);
      show("Offer sent 🚀", success: true);

    } catch (e) {
      print("ERROR: $e");
      show("Something went wrong");
    }

    setState(() => isSubmitting = false);
  }

  // ============================================================
  // 🔔 SNACKBAR
  // ============================================================

  void show(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: success ? Colors.green : null,
      ),
    );
  }

  // ============================================================
  // 🧱 UI (UNCHANGED)
  // ============================================================

  @override
  Widget build(BuildContext context) {

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),

      child: Container(
        padding: const EdgeInsets.all(18),

        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(20)),
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Center(
              child: Text(
                "Send Offer",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 12),

            Text(
              projectTitle,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              "Budget: ₹${widget.projectBudget} • Max: ₹$maxAllowed",
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                prefixText: "₹ ",
                labelText: "Your Offer",
                hintText: "Enter amount",
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: messageController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: "Message to Explorer",
                hintText: "Explain your approach...",
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isSubmitting ? null : submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF265DF5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isSubmitting
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        "Send Offer",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}