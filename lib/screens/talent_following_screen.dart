import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'explorer_profile_screen.dart'; // ✅ ADD
import 'talent_project_detail_screen.dart'; // ✅ ADD

class TalentFollowingScreen extends StatefulWidget {
  const TalentFollowingScreen({super.key});

  @override
  State<TalentFollowingScreen> createState() => _TalentFollowingScreenState();
}

class _TalentFollowingScreenState extends State<TalentFollowingScreen> {

  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  List<String> following = [];
  bool isLoading = true;

  Stream<QuerySnapshot>? projectStream;

  @override
  void initState() {
    super.initState();
    loadFollowing();
  }

  Future<void> loadFollowing() async {
    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(currentUserId)
        .get();

    final data = doc.data() as Map<String, dynamic>;

    final List<String> fetchedFollowing =
        List<String>.from(data["following"] ?? []);

    if (fetchedFollowing.isEmpty) {
      setState(() {
        following = [];
        isLoading = false;
      });
      return;
    }

    projectStream = FirebaseFirestore.instance
        .collection("projects")
        .where("userId", whereIn: fetchedFollowing)
        .snapshots();

    setState(() {
      following = fetchedFollowing;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (following.isEmpty) {
      return const Center(child: Text("No followed explorers"));
    }

    return StreamBuilder<QuerySnapshot>(
      stream: projectStream,
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return const Center(child: Text("No projects yet"));
        }

        docs.sort((a, b) {
          final aTime = a["createdAt"];
          final bTime = b["createdAt"];

          if (aTime == null) return 1;
          if (bTime == null) return -1;

          return (bTime as Timestamp)
              .compareTo(aTime as Timestamp);
        });

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {

            final doc = docs[index];
            final project =
                doc.data() as Map<String, dynamic>;

            final explorerId = project["userId"];

            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection("users")
                  .doc(explorerId)
                  .get(),
              builder: (context, userSnap) {

                String explorerName = "Loading...";

                if (userSnap.hasData && userSnap.data!.exists) {
                  final userData =
                      userSnap.data!.data() as Map<String, dynamic>;
                  explorerName = userData["username"] ?? "Explorer";
                }

                return GestureDetector(

                  // ✅ PROJECT CLICK
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TalentProjectDetailScreen(
                          project: project,
                        ),
                      ),
                    );
                  },

                  child: Container(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [

                        // ✅ CLICKABLE EXPLORER NAME
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ExplorerProfileScreen(
                                  explorerId: explorerId,
                                ),
                              ),
                            );
                          },
                          child: Text(
                            explorerName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF265DF5),
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          project["title"] ?? "",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          project["description"] ?? "",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 10),

                        Row(
                          children: [
                            const Icon(Icons.currency_rupee, size: 16),
                            Text(project["budget"].toString()),
                            const Spacer(),
                            Text(project["time"] ?? ""),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}