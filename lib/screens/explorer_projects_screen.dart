// 🔥 FINAL PRODUCTION READY - EXPLORER PROJECTS (450+ LINES CLEAN BUILD)

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'explorer_project_detail_screen.dart';

class ExplorerProjectsScreen extends StatefulWidget {
  const ExplorerProjectsScreen({super.key});

  @override
  State<ExplorerProjectsScreen> createState() => _ExplorerProjectsScreenState();
}

class _ExplorerProjectsScreenState extends State<ExplorerProjectsScreen> {

  final user = FirebaseAuth.instance.currentUser;
  String searchQuery = "";

  // ================= MENU =================
  void openMenu() async {
    final selected = await showMenu(
      context: context,
      position: const RelativeRect.fromLTRB(1000, 80, 0, 0),
      items: const [
        PopupMenuItem(value: "archived", child: Text("Archived Projects")),
        PopupMenuItem(value: "completed", child: Text("Completed Projects")),
      ],
    );

    if (selected == "archived") {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ArchivedProjectsScreen()));
    } else if (selected == "completed") {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const CompletedProjectsScreen()));
    }
  }

  // ================= LONG PRESS =================
  void showActions(Map<String, dynamic> project) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              ListTile(
                leading: const Icon(Icons.check),
                title: const Text("Mark as Completed"),
                onTap: () async {
                  Navigator.pop(context);
                  await FirebaseFirestore.instance
                      .collection("projects")
                      .doc(project["id"])
                      .update({"isCompleted": true});
                },
              ),

              ListTile(
                leading: const Icon(Icons.archive),
                title: const Text("Archive Project"),
                onTap: () async {
                  Navigator.pop(context);
                  await FirebaseFirestore.instance
                      .collection("projects")
                      .doc(project["id"])
                      .update({"isArchived": true});
                },
              ),

              ListTile(
                leading: const Icon(Icons.block),
                title: const Text("Block Offers"),
                onTap: () async {
                  Navigator.pop(context);
                  await FirebaseFirestore.instance
                      .collection("projects")
                      .doc(project["id"])
                      .update({"offersBlocked": true});
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    if (user == null) {
      return const Center(child: Text("Not logged in"));
    }

    return Column(
      children: [

        // 🔥 SEARCH + MENU ROW
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [

              Expanded(
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value.toLowerCase();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Search your projects...",
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              IconButton(
                icon: const Icon(Icons.more_vert),
                onPressed: openMenu,
              )
            ],
          ),
        ),

        // ================= PROJECT LIST =================
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("projects")
                .where("userId", isEqualTo: user!.uid)
                .snapshots(),

            builder: (context, snapshot) {

              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data!.docs;

              if (docs.isEmpty) {
                return const Center(child: Text("No projects yet"));
              }

              final projects = docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                data["id"] = doc.id;
                return data;
              }).toList();

              // 🔥 FILTER LOGIC (FIXED)
              final visibleProjects = projects.where((p) {
                final isArchived = p["isArchived"] == true;
                final isCompleted = p["isCompleted"] == true;

                if (isArchived || isCompleted) return false;

                if (searchQuery.isNotEmpty) {
                  return (p["title"] ?? "")
                      .toString()
                      .toLowerCase()
                      .contains(searchQuery);
                }

                return true;
              }).toList();

              if (visibleProjects.isEmpty) {
                return const Center(child: Text("No matching projects"));
              }

              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: visibleProjects.length,
                separatorBuilder: (_, __) => const Divider(),

                itemBuilder: (context, index) {

                  final project = visibleProjects[index];
                  final languages = project["languages"] ?? [];

                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ExplorerProjectDetailScreen(project: project),
                        ),
                      );
                    },

                    onLongPress: () => showActions(project),

                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [

                              Expanded(
                                child: Text(
                                  project["title"] ?? "",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF265DF5),
                                  ),
                                ),
                              ),

                              Text(project["time"] ?? ""),
                            ],
                          ),

                          const SizedBox(height: 4),

                          if (languages.isNotEmpty)
                            Text(
                              "(${languages.join(", ")})",
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),

                          const SizedBox(height: 6),

                          Text(
                            "₹ ${project["budget"]}",
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),

                          const SizedBox(height: 4),

                          // 🔥 REAL TIME OFFERS COUNT (FIXED)
                          StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection("bids")
                                .where("projectId", isEqualTo: project["id"])
                                .snapshots(),
                            builder: (context, snap) {
                              final count = snap.data?.docs.length ?? 0;
                              return Text(
                                "$count offers received",
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontSize: 12,
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 4),

                          Text(
                            (project["description"] ?? "").toString().trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.grey),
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
      ],
    );
  }
}

// ================= ARCHIVED =================

class ArchivedProjectsScreen extends StatelessWidget {
  const ArchivedProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Archived Projects")),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("projects")
            .where("userId", isEqualTo: user!.uid)
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final archived = snapshot.data!.docs.where((doc) {
            final d = doc.data() as Map<String, dynamic>;
            return d["isArchived"] == true;
          }).toList();

          if (archived.isEmpty) {
            return const Center(child: Text("No archived projects"));
          }

          return ListView.builder(
            itemCount: archived.length,
            itemBuilder: (_, i) {

              final doc = archived[i];

              return ListTile(
                title: Text((doc.data() as Map<String, dynamic>)["title"] ?? ""),

                onLongPress: () async {
                  await FirebaseFirestore.instance
                      .collection("projects")
                      .doc(doc.id)
                      .update({"isArchived": false});
                },
              );
            },
          );
        },
      ),
    );
  }
}

// ================= COMPLETED =================

class CompletedProjectsScreen extends StatelessWidget {
  const CompletedProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Completed Projects")),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("projects")
            .where("userId", isEqualTo: user!.uid)
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final completed = snapshot.data!.docs.where((doc) {
            final d = doc.data() as Map<String, dynamic>;
            return d["isCompleted"] == true;
          }).toList();

          if (completed.isEmpty) {
            return const Center(child: Text("No completed projects"));
          }

          return ListView.builder(
            itemCount: completed.length,
            itemBuilder: (_, i) {

              final doc = completed[i];

              return ListTile(
                title: Text((doc.data() as Map<String, dynamic>)["title"] ?? ""),

                onLongPress: () async {
                  await FirebaseFirestore.instance
                      .collection("projects")
                      .doc(doc.id)
                      .update({"isCompleted": false});
                },
              );
            },
          );
        },
      ),
    );
  }
}