// ================= FINAL STABLE TALENT COMMON ROOM =================

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'talent_project_detail_screen.dart';
import 'talent_archived_projects_screen.dart';

class TalentCommonRoomScreen extends StatefulWidget {
  const TalentCommonRoomScreen({super.key});

  @override
  State<TalentCommonRoomScreen> createState() =>
      _TalentCommonRoomScreenState();
}

class _TalentCommonRoomScreenState
    extends State<TalentCommonRoomScreen> {

  final user = FirebaseAuth.instance.currentUser;

  double minBudget = 0;
  double maxBudget = 50000;

  double minDays = 1;
  double maxDays = 60;

  String sortType = "new";

  Map<String, bool> archivedMap = {};

  // ✅ NEW: USER MATCH DATA
  List<dynamic> userSkills = [];
  List<dynamic> userLanguages = [];

  // ================= SAFE PARSERS =================
  int parseBudget(dynamic val) {
    if (val is int) return val;
    if (val is String) return int.tryParse(val) ?? 0;
    return 0;
  }

  int parseDays(String time) {
    return int.tryParse(time.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  }

  Timestamp parseTimestamp(dynamic val) {
    if (val is Timestamp) return val;
    return Timestamp.now();
  }

  // ✅ NEW: MATCH FUNCTION
  bool matchTalentPreferences(
    Map<String, dynamic> project,
  ) {
    final List<dynamic> projectSkills = project["skills"] ?? [];
    final List<dynamic> projectLanguages = project["languages"] ?? [];

    final bool skillMatch =
        projectSkills.any((s) => userSkills.contains(s));

    final bool languageMatch =
        projectLanguages.any((l) => userLanguages.contains(l));

    return skillMatch && languageMatch;
  }

  // ================= LOAD ARCHIVE =================
  Future<void> loadArchive() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user!.uid)
          .get();

      final data = doc.data();

      if (data != null && data["archivedProjects"] != null) {
        archivedMap =
            Map<String, bool>.from(data["archivedProjects"]);
      }

      // ✅ NEW: LOAD SKILLS + LANGUAGES
      if (data != null) {
        userSkills = data["skills"] ?? [];
        userLanguages = data["languages"] ?? [];
      }

      setState(() {});
    } catch (e) {
      // silent fail (no crash)
    }
  }

  // ================= ARCHIVE =================
  Future<void> archiveProject(String id) async {

    archivedMap[id] = true;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .set({
      "archivedProjects": archivedMap,
    }, SetOptions(merge: true));

    setState(() {});
  }

  // ================= FILTER =================
  List<Map<String, dynamic>> applyFilters(
      List<Map<String, dynamic>> list) {

    return list.where((p) {

      final budget = parseBudget(p["budget"]);
      final days = parseDays(p["time"] ?? "");

      final inBudget =
          budget >= minBudget && budget <= maxBudget;

      final inDays =
          days >= minDays && days <= maxDays;

      return inBudget && inDays;

    }).toList();
  }

  // ================= SORT =================
  List<Map<String, dynamic>> applySort(
      List<Map<String, dynamic>> list) {

    try {

      if (sortType == "new") {
        list.sort((a, b) =>
            parseTimestamp(b["createdAt"])
                .compareTo(parseTimestamp(a["createdAt"])));
      }

      if (sortType == "old") {
        list.sort((a, b) =>
            parseTimestamp(a["createdAt"])
                .compareTo(parseTimestamp(b["createdAt"])));
      }

      if (sortType == "high") {
        list.sort((a, b) =>
            parseBudget(b["budget"])
                .compareTo(parseBudget(a["budget"])));
      }

      if (sortType == "low") {
        list.sort((a, b) =>
            parseBudget(a["budget"])
                .compareTo(parseBudget(b["budget"])));
      }

    } catch (e) {}

    return list;
  }

  // ================= MENU =================
  void openMenu() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              ListTile(
                title: const Text("Filters"),
                onTap: () {
                  Navigator.pop(context);
                  openFilters();
                },
              ),

              ListTile(
                title: const Text("Sort By"),
                onTap: () {
                  Navigator.pop(context);
                  openSort();
                },
              ),

              ListTile(
                title: const Text("Archived Projects"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const TalentArchivedProjectsScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ================= FILTER UI =================
  void openFilters() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  const Text("Budget"),

                  RangeSlider(
                    values: RangeValues(minBudget, maxBudget),
                    min: 0,
                    max: 50000,
                    onChanged: (val) {
                      setModalState(() {
                        minBudget = val.start;
                        maxBudget = val.end;
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  const Text("Timeline"),

                  RangeSlider(
                    values: RangeValues(minDays, maxDays),
                    min: 1,
                    max: 60,
                    onChanged: (val) {
                      setModalState(() {
                        minDays = val.start;
                        maxDays = val.end;
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  ElevatedButton(
                    onPressed: () {
                      setState(() {});
                      Navigator.pop(context);
                    },
                    child: const Text("Apply"),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ================= SORT UI =================
  void openSort() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            ListTile(
              title: const Text("Newest First"),
              onTap: () {
                sortType = "new";
                setState(() {});
                Navigator.pop(context);
              },
            ),

            ListTile(
              title: const Text("Oldest First"),
              onTap: () {
                sortType = "old";
                setState(() {});
                Navigator.pop(context);
              },
            ),

            ListTile(
              title: const Text("Price High → Low"),
              onTap: () {
                sortType = "high";
                setState(() {});
                Navigator.pop(context);
              },
            ),

            ListTile(
              title: const Text("Price Low → High"),
              onTap: () {
                sortType = "low";
                setState(() {});
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  // ================= INIT =================
  @override
  void initState() {
    super.initState();
    loadArchive();
  }

  // ================= BUILD =================
  @override
  Widget build(BuildContext context) {

    return Column(
      children: [

        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 10),
          child: Row(
            children: [

              const Expanded(
                child: Text(
                  "Projects",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              IconButton(
                icon: const Icon(Icons.more_vert),
                onPressed: openMenu,
              )
            ],
          ),
        ),

        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("projects")
                .orderBy("createdAt", descending: true)
                .snapshots(),
            builder: (context, snapshot) {

              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator());
              }

              if (!snapshot.hasData ||
                  snapshot.data!.docs.isEmpty) {
                return const Center(
                    child: Text("No projects found"));
              }

              List<Map<String, dynamic>> list =
                  snapshot.data!.docs.map((doc) {
                final data =
                    doc.data() as Map<String, dynamic>;
                data["id"] = doc.id;
                return data;
              }).toList();

              list = list
                  .where((p) =>
                      archivedMap[p["id"]] != true)
                  .toList();

              // ✅ NEW: MATCH FILTER (CORE LOGIC)
              list = list
                  .where((p) => matchTalentPreferences(p))
                  .toList();

              list = applyFilters(list);
              list = applySort(list);

              return ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, i) {

                  final p = list[i];

                  return GestureDetector(

                    onLongPress: () =>
                        archiveProject(p["id"]),

                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              TalentProjectDetailScreen(
                            project: p,
                          ),
                        ),
                      );
                    },

                    child: Container(
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                              color: Colors.grey.shade300),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [

                          Text(
                            p["title"] ?? "",
                            style: const TextStyle(
                              color: Color(0xFF265DF5),
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(p["description"] ?? ""),

                          const SizedBox(height: 8),

                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(p["time"] ?? ""),
                              Text(
                                "₹ ${parseBudget(p["budget"])}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        )
      ],
    );
  }
}