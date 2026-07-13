
// ================= ARCHIVED PROJECTS SCREEN =================

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'talent_project_detail_screen.dart';

class TalentArchivedProjectsScreen extends StatefulWidget {
  const TalentArchivedProjectsScreen({super.key});

  @override
  State<TalentArchivedProjectsScreen> createState() =>
      _TalentArchivedProjectsScreenState();
}

class _TalentArchivedProjectsScreenState
    extends State<TalentArchivedProjectsScreen> {

  final user = FirebaseAuth.instance.currentUser;

  Map<String, bool> archivedMap = {};

  // ================= LOAD ARCHIVED =================

  Future<void> loadArchived() async {

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .get();

    final data = doc.data();

    if (data != null && data["archivedProjects"] != null) {
      archivedMap =
          Map<String, bool>.from(data["archivedProjects"]);
    }

    setState(() {});
  }

  // ================= UNARCHIVE =================

  Future<void> unarchiveProject(String projectId) async {

    archivedMap[projectId] = false;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .set({
      "archivedProjects": archivedMap,
    }, SetOptions(merge: true));

    setState(() {});
  }

  // ================= INIT =================

  @override
  void initState() {
    super.initState();
    loadArchived();
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        backgroundColor: const Color(0xFF265DF5),
        title: const Text("Archived Projects"),
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("projects")
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator());
          }

          List<Map<String, dynamic>> projects =
              snapshot.data!.docs.map((doc) {
            final data = doc.data();
            data["id"] = doc.id;
            return data;
          }).toList();

          // 🔥 ONLY ARCHIVED
          projects = projects
              .where((p) => archivedMap[p["id"]] == true)
              .toList();

          if (projects.isEmpty) {
            return const Center(
              child: Text("No archived projects"),
            );
          }

          return ListView.builder(
            itemCount: projects.length,
            itemBuilder: (context, index) {

              final project = projects[index];

              return GestureDetector(

                onLongPress: () {
                  unarchiveProject(project["id"]);
                },

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          TalentProjectDetailScreen(
                        project: project,
                      ),
                    ),
                  );
                },

                child: Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 6,
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [

                          Expanded(
                            child: Text(
                              project["title"] ?? "",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF265DF5),
                              ),
                            ),
                          ),

                          const Text(
                            "Archived",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          )
                        ],
                      ),

                      const SizedBox(height: 6),

                      Text(
                        project["description"] ?? "",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 8),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(project["time"] ?? ""),
                          Text(
                            "₹ ${project["budget"]}",
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        "Long press to unarchive",
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}