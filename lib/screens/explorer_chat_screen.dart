// 🔥 FINAL VERSION — CONNECTED TO REAL PROFILE SCREEN
// 🔥 NO UI LOSS — IMPROVED + EXTENDED

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/messages_service.dart';
import '../services/users_service.dart';
import 'talent_profile_screen.dart'; // ✅ FIXED

class ExplorerChatScreen extends StatefulWidget {
  final String conversationId;
  final String explorerId;

  const ExplorerChatScreen({
    super.key,
    required this.conversationId,
    required this.explorerId,
  });

  @override
  State<ExplorerChatScreen> createState() => _ExplorerChatScreenState();
}

class _ExplorerChatScreenState extends State<ExplorerChatScreen> {

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  Map<String, dynamic>? conversationData;
  Map<String, dynamic>? projectData;
  Map<String, dynamic>? bidData;

  bool isLoading = true;

  String talentId = "";
  String talentName = "";

  bool isTyping = false;

  @override
  void initState() {
    super.initState();
    _init();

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

  Future<void> _init() async {
    await _loadConversation();
    await _loadProject();
    await _loadBid();

    setState(() {
      isLoading = false;
    });
  }

  Future<void> _loadConversation() async {

    final currentUserId = auth.currentUser!.uid;

    final doc = await firestore
        .collection("conversations")
        .doc(widget.conversationId)
        .get();

    final data = doc.data();
    if (data == null) return;

    conversationData = data;

    final participants = List<String>.from(data["participants"] ?? []);

    talentId = participants.firstWhere(
      (id) => id != currentUserId,
      orElse: () => "",
    );

    final userDoc =
        await firestore.collection("users").doc(talentId).get();

    if (userDoc.exists) {
      talentName = userDoc["username"]
          ?? userDoc["name"]
          ?? "Talent";
    }
  }

  Future<void> _loadProject() async {
    final projectId = conversationData?["projectId"];
    if (projectId == null) return;

    final doc =
        await firestore.collection("projects").doc(projectId).get();

    projectData = doc.data();
  }

  Future<void> _loadBid() async {
    final bidId = conversationData?["bidId"];
    if (bidId == null) return;

    final doc =
        await firestore.collection("bids").doc(bidId).get();

    bidData = doc.data();
  }

  String get projectTitle => projectData?["title"] ?? "Project";

  // 🔥 PROFILE NAVIGATION FIXED
  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TalentProfileScreen(
          userId: talentId,
          isReadOnly: true,
        ),
      ),
    );
  }

  Future<void> sendMessage() async {

    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final currentUserId = auth.currentUser!.uid;

    final receiverId =
        currentUserId == widget.explorerId
            ? talentId
            : widget.explorerId;

    await MessagesService.sendMessage(
      conversationId: widget.conversationId,
      senderId: currentUserId,
      receiverId: receiverId,
      message: text,
    );

    await firestore.collection("conversations")
        .doc(widget.conversationId)
        .update({"typingUserId": ""});

    _controller.clear();
    _scrollToBottom();
  }

  void _onTyping(String value) async {
    final currentUserId = auth.currentUser!.uid;

    await firestore.collection("conversations")
        .doc(widget.conversationId)
        .update({
      "typingUserId": value.isEmpty ? "" : currentUserId,
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _buildStatus(Map<String, dynamic> userData) {

    final isOnline = userData["isOnline"] ?? false;
    final isVisible = userData["isOnlineVisible"] ?? true;
    final lastActive = userData["lastActiveAt"];

    if (!isVisible) {
      return const Text("Offline", style: TextStyle(fontSize: 12));
    }

    if (isOnline) {
      return const Text("Online", style: TextStyle(fontSize: 12));
    }

    if (lastActive == null) {
      return const Text("Offline", style: TextStyle(fontSize: 12));
    }

    final dt = (lastActive as Timestamp).toDate();
    final diff = DateTime.now().difference(dt).inMinutes;

    return Text("Last seen $diff min ago",
        style: const TextStyle(fontSize: 12));
  }

  Widget _buildTypingIndicator() {
    return StreamBuilder<DocumentSnapshot>(
      stream: firestore
          .collection("conversations")
          .doc(widget.conversationId)
          .snapshots(),
      builder: (context, snapshot) {

        final data = snapshot.data?.data() as Map<String, dynamic>?;

        if (data == null) return const SizedBox();

        final typingUserId = data["typingUserId"];

        if (typingUserId == null ||
            typingUserId == "" ||
            typingUserId == auth.currentUser!.uid) {
          return const SizedBox();
        }

        return const Padding(
          padding: EdgeInsets.only(left: 16, bottom: 6),
          child: Text("Typing...",
              style: TextStyle(fontSize: 12, color: Colors.grey)),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        "Start the conversation 🚀",
        style: TextStyle(color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final currentUserId = auth.currentUser!.uid;
    final status = bidData?["status"];
    final amount = bidData?["amount"];

    return Scaffold(

      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        backgroundColor: const Color(0xFF265DF5),
        elevation: 2,
        title: StreamBuilder<DocumentSnapshot>(
          stream: UsersService.streamUser(talentId),
          builder: (context, snapshot) {

            final userData = snapshot.data?.data() as Map<String, dynamic>?;

            return GestureDetector(
              onTap: openProfile,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    talentName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  Text(
                    projectTitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),

                  if (userData != null) _buildStatus(userData),
                ],
              ),
            );
          },
        ),
      ),

      body: Column(
        children: [

          if (status != "accepted")
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              color: Colors.orange.shade50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Offer: ₹$amount"),
                  const Text("Pending")
                ],
              ),
            ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: firestore
                  .collection("messages")
                  .where("conversationId",
                      isEqualTo: widget.conversationId)
                  .snapshots(),
              builder: (context, snapshot) {

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) return _buildEmptyState();

                docs.sort((a, b) {
                  final aTime = a["createdAt"];
                  final bTime = b["createdAt"];
                  if (aTime == null || bTime == null) return 0;
                  return aTime.compareTo(bTime);
                });

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {

                    final msg =
                        docs[index].data() as Map<String, dynamic>;

                    final isMe = msg["senderId"] == currentUserId;

                    return Align(
                      alignment: isMe
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        constraints:
                            const BoxConstraints(maxWidth: 260),
                        decoration: BoxDecoration(
                          color: isMe
                              ? const Color(0xFF265DF5)
                              : Colors.white,
                          borderRadius:
                              BorderRadius.circular(14),
                        ),
                        child: Text(
                          msg["message"] ?? "",
                          style: TextStyle(
                            color: isMe
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          _buildTypingIndicator(),

          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.white,
            child: Row(
              children: [

                Expanded(
                  child: TextField(
                    controller: _controller,
                    onChanged: _onTyping,
                    decoration: InputDecoration(
                      hintText: "Type your message...",
                      filled: true,
                      fillColor: const Color(0xFFF1F3F6),
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(25),
                        borderSide: BorderSide.none,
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
                    icon: const Icon(Icons.send,
                        color: Colors.white),
                    onPressed: sendMessage,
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