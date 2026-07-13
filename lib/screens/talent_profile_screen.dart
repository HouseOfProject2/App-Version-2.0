// 🔥 FINAL TALENT PROFILE SCREEN (READ-ONLY + EDIT MODE SUPPORTED)
// SAME UI — NO BREAK — CHAT + PROFILE BOTH USE THIS

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'talent_edit_profile_screen.dart';
import 'contact_support_screen.dart'; // ✅ ADDED

class TalentProfileScreen extends StatefulWidget {
  final String? userId;
  final bool isReadOnly;

  const TalentProfileScreen({
    super.key,
    this.userId,
    this.isReadOnly = false,
  });

  @override
  State<TalentProfileScreen> createState() =>
      _TalentProfileScreenState();
}

class _TalentProfileScreenState
    extends State<TalentProfileScreen> {

  Map<String, dynamic>? user;
  String? uid;

  Future<void> loadUser() async {

    final firebaseUser = FirebaseAuth.instance.currentUser;

    uid = widget.userId ??
        firebaseUser?.uid;

    if (uid == null) return;

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();

    user = doc.data() ?? {};

    // 🔥 SAFE DEFAULTS
    user!["portfolio"] ??= [];
    user!["bio"] ??= "";
    user!["skills"] ??= [];
    user!["languages"] ??= [];
  }

  void openMenu() {
    if (widget.isReadOnly) return;

    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          ListTile(
            title: const Text("Edit Profile"),
            onTap: () async {
              Navigator.pop(context);
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const TalentEditProfileScreen(),
                ),
              );
              setState(() {});
            },
          ),

          // ✅ CONTACT SUPPORT ADDED
          ListTile(
            title: const Text("Contact Support"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const ContactSupportScreen(),
                ),
              );
            },
          ),

          ListTile(
            title: const Text("Logout"),
            onTap: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
    );
  }

  Widget buildHeader() {

    final name = user!["fullName"] ??
        user!["username"] ??
        user!["email"] ??
        "User";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF265DF5), Color(0xFF6EA8FE)],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [

          const CircleAvatar(
            radius: 42,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, size: 40),
          ),

          const SizedBox(height: 12),

          Text(
            name,
            style: const TextStyle(
              fontSize: 18,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            (user!["bio"] ?? "").toString().isEmpty
                ? "Add your bio..."
                : user!["bio"],
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget section(String title, Widget child,
      {Widget? action}) {

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold)),
              if (action != null && !widget.isReadOnly)
                action
            ],
          ),

          const SizedBox(height: 12),

          child
        ],
      ),
    );
  }

  Widget chipList(List items) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((e) => Chip(
        label: Text(e.toString()),
        backgroundColor: const Color(0xFFEFF3FF),
      )).toList(),
    );
  }

  Widget buildPortfolio() {

    final list = user!["portfolio"] as List;

    if (list.isEmpty) {
      return const Text("No work added yet");
    }

    return Column(
      children: list.map((item) {

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [

              const Icon(Icons.link),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(item["title"] ?? "",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold)),
                    Text(
                      item["link"] ?? "",
                      style: const TextStyle(
                          color: Colors.blue,
                          fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      body: FutureBuilder(
        future: loadUser(),
        builder: (context, snapshot) {

          if (user == null) {
            return const Center(
                child: CircularProgressIndicator());
          }

          return Column(
            children: [

              Container(
                height: 50,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [

                    const Text(
                      "Profile",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),

                    if (!widget.isReadOnly)
                      IconButton(
                        icon: const Icon(Icons.more_vert),
                        onPressed: openMenu,
                      )
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  children: [

                    buildHeader(),

                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [

                          section("Skills",
                              chipList(user!["skills"])),

                          section("Languages",
                              chipList(user!["languages"])),

                          section(
                            "Portfolio",
                            buildPortfolio(),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              )
            ],
          );
        },
      ),
    );
  }
}