import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/users_service.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';
import 'contact_support_screen.dart';

class ExplorerProfileScreen extends StatefulWidget {
  final String? explorerId;

  const ExplorerProfileScreen({super.key, this.explorerId});

  @override
  State<ExplorerProfileScreen> createState() => _ExplorerProfileScreenState();
}

class _ExplorerProfileScreenState extends State<ExplorerProfileScreen> {

  String selectedTab = "live";

  bool isFollowing = false;
  bool isLoadingFollow = true;

  String getProfileId() {
    final user = FirebaseAuth.instance.currentUser;
    return widget.explorerId ?? user!.uid;
  }

  bool isOwnProfile() {
    final user = FirebaseAuth.instance.currentUser;
    return user != null && user.uid == getProfileId();
  }

  @override
  void initState() {
    super.initState();
    checkFollowStatus();
  }

  Future<void> checkFollowStatus() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(currentUser.uid)
        .get();

    final following = doc.data()?["following"] ?? [];

    setState(() {
      isFollowing = following.contains(getProfileId());
      isLoadingFollow = false;
    });
  }

  Future<void> toggleFollow() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    await UsersService.toggleFollow(
      currentUserId: currentUser.uid,
      explorerId: getProfileId(),
    );

    checkFollowStatus();
  }

  // 🔥 CLEAN MENU (REWRITTEN)
  void openMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text("Edit Profile"),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EditProfileScreen(),
                    ),
                  );
                },
              ),

              ListTile(
                leading: const Icon(Icons.support_agent),
                title: const Text("Contact Support"),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ContactSupportScreen(),
                    ),
                  );
                },
              ),

              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  "Logout",
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);

                  await FirebaseAuth.instance.signOut();

                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                    (route) => false,
                  );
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

    final profileId = getProfileId();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),

      body: SafeArea(
        child: FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection("users")
              .doc(profileId)
              .get(),
          builder: (context, snapshot) {

            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final data = snapshot.data!.data() as Map<String, dynamic>;
            final name = data["username"] ?? "User";
            final email = data["email"] ?? "";

            return Column(
              children: [

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF265DF5), Color(0xFF6EA8FE)],
                    ),
                  ),
                  child: Row(
                    children: [

                      const CircleAvatar(
                        radius: 35,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.person, size: 35),
                      ),

                      const SizedBox(width: 16),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              email,
                              style: const TextStyle(color: Colors.white70),
                            ),

                          ],
                        ),
                      ),

                      if (!isOwnProfile())
                        isLoadingFollow
                            ? const CircularProgressIndicator(color: Colors.white)
                            : ElevatedButton(
                                onPressed: toggleFollow,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                ),
                                child: Text(
                                  isFollowing ? "Following" : "Follow",
                                  style: const TextStyle(color: Colors.black),
                                ),
                              ),

                      if (isOwnProfile())
                        IconButton(
                          onPressed: openMenu,
                          icon: const Icon(Icons.more_vert, color: Colors.white),
                        ),

                    ],
                  ),
                ),

                Container(
                  color: Colors.white,
                  child: Row(
                    children: [

                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedTab = "live";
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: selectedTab == "live"
                                      ? const Color(0xFF265DF5)
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                "Live Projects",
                                style: TextStyle(
                                  color: selectedTab == "live"
                                      ? const Color(0xFF265DF5)
                                      : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedTab = "completed";
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: selectedTab == "completed"
                                      ? const Color(0xFF265DF5)
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                "Completed",
                                style: TextStyle(
                                  color: selectedTab == "completed"
                                      ? const Color(0xFF265DF5)
                                      : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                    ],
                  ),
                ),

                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection("projects")
                        .where("userId", isEqualTo: profileId)
                        .snapshots(),
                    builder: (context, snapshot) {

                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final allDocs = snapshot.data!.docs;

                      final docs = allDocs.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final status = data["status"] ?? "open";

                        if (selectedTab == "live") return status == "open";
                        if (selectedTab == "completed") return status == "completed";

                        return true;
                      }).toList();

                      if (docs.isEmpty) {
                        return const Center(child: Text("No projects yet"));
                      }

                      return ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (context, index) {

                          final doc = docs[index];
                          final project = doc.data() as Map<String, dynamic>;

                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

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
                          );
                        },
                      );
                    },
                  ),
                )

              ],
            );
          },
        ),
      ),
    );
  }
}