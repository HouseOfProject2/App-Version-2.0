// FULL FILE — TALENT CHAT SCREEN (HEADER FIXED ONLY)

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/messages_service.dart';
import '../services/users_service.dart';
import '../screens/explorer_profile_screen.dart';
import 'package:flutter/services.dart'; // ✅ ADDED

class TalentChatScreen extends StatefulWidget {
  final String conversationId;
  final String explorerId;

  const TalentChatScreen({
    super.key,
    required this.conversationId,
    required this.explorerId,
  });

  @override
  State<TalentChatScreen> createState() => _TalentChatScreenState();
}

class _TalentChatScreenState extends State<TalentChatScreen> {

  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();

  String explorerName = "Loading...";

  @override
  void initState() {
    super.initState();
    loadExplorer();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = auth.currentUser;
      if (user != null) {
        MessagesService.markMessagesAsSeen(
          conversationId: widget.conversationId,
          currentUserId: user.uid,
        );
      }
    });
  }

  Future<void> loadExplorer() async {
    final doc = await firestore.collection("users").doc(widget.explorerId).get();
    if (doc.exists) {
      setState(() {
        explorerName = doc.data()?["username"] ?? "Explorer";
      });
    }
  }

  Widget _buildStatus(Map<String, dynamic> userData) {

    final isOnline = userData["isOnline"] ?? false;
    final isVisible = userData["isOnlineVisible"] ?? true;
    final lastActive = userData["lastActiveAt"];

    if (!isVisible) return const Text("Offline", style: TextStyle(fontSize: 12, color: Colors.white70));
    if (isOnline) return const Text("Online", style: TextStyle(fontSize: 12, color: Colors.white70));

    if (lastActive == null) {
      return const Text("Offline", style: TextStyle(fontSize: 12, color: Colors.white70));
    }

    final dt = (lastActive as Timestamp).toDate();
    final diff = DateTime.now().difference(dt).inMinutes;

    return Text("Last seen $diff min ago",
        style: const TextStyle(fontSize: 12, color: Colors.white70));
  }

  void _onTyping(String value) async {
    final currentUserId = auth.currentUser!.uid;

    await firestore.collection("conversations")
        .doc(widget.conversationId)
        .set({
      "typingUserId": value.isEmpty ? "" : currentUserId,
    }, SetOptions(merge: true));
  }

  void openExplorerProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExplorerProfileScreen(
          explorerId: widget.explorerId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      /// 🔥 HEADER FIX (LIKE LOGIN SCREEN)
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 12,
              left: 16,
              right: 16,
              bottom: 10,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF1A4ED8),
                  Color(0xFF265DF5),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [

                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),

                const SizedBox(width: 4),

                Expanded(
                  child: StreamBuilder<DocumentSnapshot>(
                    stream: UsersService.streamUser(widget.explorerId),
                    builder: (context, snapshot) {

                      final userData =
                          snapshot.data?.data() as Map<String, dynamic>?;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [

                          GestureDetector(
                            onTap: openExplorerProfile,
                            child: Text(
                              explorerName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          if (userData != null) _buildStatus(userData),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      /// REST SAME (UNCHANGED)
      body: Column(
        children: [

          StreamBuilder<DocumentSnapshot>(
            stream: firestore
                .collection("conversations")
                .doc(widget.conversationId)
                .snapshots(),
            builder: (context, snapshot) {

              if (!snapshot.hasData || !snapshot.data!.exists) {
                return const SizedBox.shrink();
              }

              final data =
                  snapshot.data!.data() as Map<String, dynamic>?;

              if (data == null) return const SizedBox.shrink();

              final typingUser = data["typingUserId"] ?? "";

              if (typingUser == widget.explorerId) {
                return Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: const [
                      SizedBox(width: 10),
                      CircularProgressIndicator(strokeWidth: 2),
                      SizedBox(width: 8),
                      Text("Typing...")
                    ],
                  ),
                );
              }

              return const SizedBox.shrink();
            },
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: firestore
                  .collection("messages")
                  .where("conversationId", isEqualTo: widget.conversationId)
                  .snapshots(),
              builder: (context, snapshot) {

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];

                docs.sort((a, b) {
                  final aTime = a["createdAt"];
                  final bTime = b["createdAt"];

                  if (aTime == null) return 1;
                  if (bTime == null) return -1;

                  return (bTime as Timestamp)
                      .compareTo(aTime as Timestamp);
                });

                return ListView.builder(
                  controller: scrollController,
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {

                    final data = docs[index].data() as Map<String, dynamic>;

                    final message = data["message"] ?? "";
                    final senderId = data["senderId"] ?? "";
                    final timestamp = data["createdAt"];

                    final isMe = senderId == user!.uid;

                    DateTime time = DateTime.now();
                    if (timestamp != null) {
                      time = (timestamp as Timestamp).toDate();
                    }

                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        constraints: const BoxConstraints(maxWidth: 260),
                        decoration: BoxDecoration(
                          color: isMe
                              ? const Color(0xFF265DF5)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 4,
                            )
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Text(
                              message,
                              style: TextStyle(
                                color: isMe ? Colors.white : Colors.black,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              "${time.hour}:${time.minute.toString().padLeft(2, '0')}",
                              style: TextStyle(
                                fontSize: 10,
                                color: isMe ? Colors.white70 : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.white,
            child: Row(
              children: [

                Expanded(
                  child: TextField(
                    controller: controller,
                    onChanged: _onTyping,
                    decoration: InputDecoration(
                      hintText: "Type a message...",
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF265DF5),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: () async {

                      if (controller.text.trim().isEmpty) return;

                      final text = controller.text.trim();
                      controller.clear();

                      await MessagesService.sendMessage(
                        conversationId: widget.conversationId,
                        senderId: user!.uid,
                        receiverId: widget.explorerId,
                        message: text,
                      );

                      await firestore.collection("conversations")
                          .doc(widget.conversationId)
                          .set({
                        "typingUserId": "",
                      }, SetOptions(merge: true));

                      scrollController.animateTo(
                        0,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    },
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}