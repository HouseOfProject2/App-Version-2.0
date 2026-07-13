// 🔥 FINAL CTO VERSION — EXTENDED UI + DIRECT CHAT SYSTEM (NO SHORTCUTS)

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'edit_project_screen.dart';
import 'explorer_chat_screen.dart';

class ExplorerProjectDetailScreen extends StatefulWidget {
  final Map<String, dynamic> project;

  const ExplorerProjectDetailScreen({
    super.key,
    required this.project,
  });

  @override
  State<ExplorerProjectDetailScreen> createState() =>
      _ExplorerProjectDetailScreenState();
}

class _ExplorerProjectDetailScreenState
    extends State<ExplorerProjectDetailScreen> {

  late Map<String, dynamic> project;
  bool isLoading = false;

  int chatCount = 0;

  @override
  void initState() {
    super.initState();
    project = Map<String, dynamic>.from(widget.project);
    _loadChatCount();
  }

  // 🔥 CHAT COUNT (REAL DATA)
  Future<void> _loadChatCount() async {
    final snapshot = await FirebaseFirestore.instance
        .collection("conversations")
        .where("projectId", isEqualTo: project["id"])
        .get();

    setState(() {
      chatCount = snapshot.docs.length;
    });
  }

  // 🔥 REFRESH
  Future<void> refreshProject() async {
    setState(() => isLoading = true);

    final doc = await FirebaseFirestore.instance
        .collection("projects")
        .doc(project["id"])
        .get();

    if (doc.exists) {
      project = doc.data()!;
      project["id"] = doc.id;
    }

    await _loadChatCount();

    setState(() => isLoading = false);
  }

  // 🔥 DIRECT CHAT OPEN LOGIC
  Future<void> openProjectChats() async {

    final snapshot = await FirebaseFirestore.instance
        .collection("conversations")
        .where("projectId", isEqualTo: project["id"])
        .get();

    if (snapshot.docs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No chats yet 🚀")),
      );
      return;
    }

    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    if (snapshot.docs.length == 1) {

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ExplorerChatScreen(
            conversationId: snapshot.docs.first.id,
            explorerId: currentUserId,
          ),
        ),
      );

      return;
    }

    // 🔥 MULTI CHAT LIST (PREMIUM UI)
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ProjectChatsList(
          conversations: snapshot.docs,
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 17,
        ),
      ),
    );
  }

  Widget chipList(List<dynamic>? items) {
    if (items == null || items.isEmpty) {
      return const Text("Not specified");
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: items.map((e) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF3FF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            e.toString(),
            style: const TextStyle(fontSize: 13),
          ),
        );
      }).toList(),
    );
  }

  // 🔥 NEW PREMIUM HEADER
  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF265DF5), Color(0xFF4B8DF8)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            project["title"] ?? "",
            style: const TextStyle(
              fontSize: 20,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [

              const Icon(Icons.currency_rupee,
                  color: Colors.white, size: 18),

              Text(
                project["budget"].toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Spacer(),

              Text(
                project["time"] ?? "",
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [

              const Icon(Icons.chat_bubble_outline,
                  color: Colors.white70, size: 16),

              const SizedBox(width: 6),

              Text(
                "$chatCount chats",
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final projectId = project["id"];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),

      appBar: AppBar(
        backgroundColor: const Color(0xFF265DF5),
        title: const Text("Project"),
      ),

      body: SafeArea(
        child: Column(
          children: [

            if (isLoading)
              const LinearProgressIndicator(),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    _buildHeaderCard(),

                    if ((project["short"] ?? "").toString().isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            sectionTitle("Overview"),
                            Text(project["short"]),
                          ],
                        ),
                      ),

                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          sectionTitle("Description"),
                          Text(project["description"] ?? ""),
                        ],
                      ),
                    ),

                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          sectionTitle("Skills Required"),
                          chipList(project["skills"]),
                        ],
                      ),
                    ),

                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          sectionTitle("Languages"),
                          chipList(project["languages"]),
                        ],
                      ),
                    ),

                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),

            // 🔥 ACTIONS
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Column(
                children: [

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade300,
                      ),
                      onPressed: () async {

                        final updated = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                EditProjectScreen(project: project),
                          ),
                        );

                        if (updated == true) {
                          await refreshProject();
                        }
                      },
                      child: const Text(
                        "Edit Project",
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF265DF5),
                      ),
                      onPressed: openProjectChats,
                      child: const Text("View Chats"),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

// 🔥 INLINE CHAT LIST SCREEN (EXTENDED — PREMIUM)
class _ProjectChatsList extends StatelessWidget {
  final List<QueryDocumentSnapshot> conversations;

  const _ProjectChatsList({
    required this.conversations,
  });

  @override
  Widget build(BuildContext context) {

    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Chats"),
        backgroundColor: const Color(0xFF265DF5),
      ),
      body: ListView.builder(
        itemCount: conversations.length,
        itemBuilder: (context, index) {

          final doc = conversations[index];
          final data = doc.data() as Map<String, dynamic>;

          final participants =
              List<String>.from(data["participants"] ?? []);

          final talentId = participants.firstWhere(
            (id) => id != currentUserId,
            orElse: () => "",
          );

          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection("users")
                .doc(talentId)
                .get(),
            builder: (context, snapshot) {

              String name = "Talent";

              if (snapshot.hasData && snapshot.data!.exists) {
                final user = snapshot.data!.data()
                    as Map<String, dynamic>;
                name = user["username"] ?? "Talent";
              }

              return ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.person),
                ),
                title: Text(name),
                subtitle: const Text("Tap to open chat"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExplorerChatScreen(
                        conversationId: doc.id,
                        explorerId: currentUserId,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}