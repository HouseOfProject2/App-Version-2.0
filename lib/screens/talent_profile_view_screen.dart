import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TalentProfileViewScreen extends StatefulWidget {
  final String userId; // ✅ FIXED (was talentId)
  final bool isReadOnly; // ✅ NEW

  const TalentProfileViewScreen({
    super.key,
    required this.userId,
    this.isReadOnly = false, // default
  });

  @override
  State<TalentProfileViewScreen> createState() =>
      _TalentProfileViewScreenState();
}

class _TalentProfileViewScreenState
    extends State<TalentProfileViewScreen> {

  Map<String, dynamic>? user;

  Future<void> loadUser() async {

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(widget.userId) // ✅ FIXED
        .get();

    user = doc.data();

    user ??= {};

    user!["portfolio"] ??= [];
    user!["bio"] ??= "";
    user!["username"] ??= "username";
    user!["compassionScore"] ??= 0;
    user!["skills"] ??= [];
    user!["languages"] ??= [];
  }

  // ================= HEADER =================
  Widget buildHeader() {

    return Container(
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
            user!["username"],
            style: const TextStyle(
              fontSize: 18,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            (user!["bio"] ?? "").toString().isEmpty
                ? "No bio available"
                : user!["bio"],
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star,
                  color: Colors.orange, size: 18),
              const SizedBox(width: 6),
              Text(
                (user!["compassionScore"] ?? 0).toString(),
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget section(String title, Widget child) {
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
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.bold)),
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
      children: items
          .map((e) => Chip(
                label: Text(e.toString()),
                backgroundColor:
                    const Color(0xFFEFF3FF),
              ))
          .toList(),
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

    return FutureBuilder(
      future: loadUser(),
      builder: (context, snapshot) {

        if (user == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF7F8FA),

          appBar: AppBar(
            title: const Text("Talent Profile"),

            // ✅ READY FOR READ ONLY MODE
            actions: widget.isReadOnly
                ? [] // 👈 explorer sees nothing
                : [
                    PopupMenuButton(
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: "edit",
                          child: Text("Edit Profile"),
                        ),
                      ],
                    )
                  ],
          ),

          body: ListView(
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

                    section("Portfolio", buildPortfolio()),
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }
}