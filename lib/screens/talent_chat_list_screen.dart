// ===============================
// HOUSE OF PROJECTS
// PREMIUM CHAT LIST (ADVANCED UI)
// ===============================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'talent_chat_screen.dart';

// ===============================
// MAIN SCREEN
// ===============================

class TalentChatListScreen extends StatefulWidget {
  const TalentChatListScreen({super.key});

  @override
  State<TalentChatListScreen> createState() =>
      _TalentChatListScreenState();
}

class _TalentChatListScreenState
    extends State<TalentChatListScreen>
    with SingleTickerProviderStateMixin {

  late TabController _tabController;

  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  Map<String, bool> expanded = {};

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Color(0xFF1E4DFF),
        statusBarIconBrightness: Brightness.light,
      ),
    );

    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {

    final user = _auth.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Not logged in")),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FF),
      body: Column(
        children: [
          _header(),
          _tabs(),
          _content(user.uid),
        ],
      ),
    );
  }

  // ================= HEADER =================

  Widget _header() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 55, 20, 25),
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1E4DFF), Color(0xFF5A8BFF)],
        ),
      ),
      child: const Text(
        "Chats",
        style: TextStyle(
          color: Colors.white,
          fontSize: 26,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ================= TABS =================

  Widget _tabs() {
    return Container(
      margin: const EdgeInsets.all(12),
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFFEDEFF5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        children: [

          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            alignment: _tabController.index == 0
                ? Alignment.centerLeft
                : Alignment.centerRight,
            child: Container(
              width: MediaQuery.of(context).size.width / 2 - 18,
              margin: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF265DF5), Color(0xFF4A7BFF)],
                ),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 8,
                  )
                ],
              ),
            ),
          ),

          Row(
            children: [
              _tabText("Active", 0),
              _tabText("Pending", 1),
            ],
          )
        ],
      ),
    );
  }

  Widget _tabText(String text, int index) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          _tabController.animateTo(index);
          setState(() {});
        },
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: _tabController.index == index
                  ? Colors.white
                  : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  // ================= CONTENT =================

  Widget _content(String uid) {
    return Expanded(
      child: TabBarView(
        controller: _tabController,
        children: [
          _active(uid),
          _pending(uid),
        ],
      ),
    );
  }

  // ================= ACTIVE =================

  Widget _active(String uid) {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection("conversations")
          .where("talentId", isEqualTo: uid)
          .snapshots(),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        Map<String, List<QueryDocumentSnapshot>> grouped = {};

        for (var doc in docs) {
          final data = doc.data() as Map<String, dynamic>;
          final pid = data["projectId"];

          grouped.putIfAbsent(pid, () => []);
          grouped[pid]!.add(doc);
        }

        final keys = grouped.keys.toList();

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: keys.length,
          itemBuilder: (context, i) {

            final chats = grouped[keys[i]]!;
            final first = chats.first.data() as Map<String, dynamic>;

            final isOpen = expanded[keys[i]] ?? false;

            return Column(
              children: [

                // ===== FOLDER =====

                GestureDetector(
                  onTap: () {
                    setState(() {
                      expanded[keys[i]] = !isOpen;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFEAF0FF), Colors.white],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                        )
                      ],
                    ),
                    child: Row(
                      children: [

                        // folder icon
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF265DF5).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.folder,
                            color: Color(0xFF265DF5),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                first["projectTitle"] ?? "",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${chats.length} conversations",
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Icon(
                          isOpen
                              ? Icons.expand_less
                              : Icons.expand_more,
                        )
                      ],
                    ),
                  ),
                ),

                // ===== EXPANDED =====

                if (isOpen)
                  ...chats.map((doc) {

                    final data =
                        doc.data() as Map<String, dynamic>;

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TalentChatScreen(
                              conversationId: doc.id,
                              explorerId: data["explorerId"],
                            ),
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(
                            left: 18, bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  Colors.black.withOpacity(0.02),
                              blurRadius: 6,
                            )
                          ],
                        ),
                        child: Row(
                          children: [

                            const Icon(
                                Icons.chat_bubble_outline),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Text(
                                data["lastMessage"] ?? "",
                                maxLines: 1,
                                overflow:
                                    TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            );
          },
        );
      },
    );
  }

  // ================= PENDING =================

  Widget _pending(String uid) {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection("bids")
          .where("talentId", isEqualTo: uid)
          .where("status", isEqualTo: "pending")
          .snapshots(),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, i) {

            final data =
                docs[i].data() as Map<String, dynamic>;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFEAF0FF), Colors.white],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    data["projectTitle"] ?? "",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text("₹ ${data["amount"]}"),
                  const SizedBox(height: 6),
                  Text(data["message"] ?? ""),
                ],
              ),
            );
          },
        );
      },
    );
  }
}