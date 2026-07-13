// 🔥 FINAL TALENT EDIT PROFILE (SKILLS + LANGUAGE SELECTOR + FIREBASE)

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'advanced_skills_screen.dart';
import 'language_selector_screen.dart';

class TalentEditProfileScreen extends StatefulWidget {
  const TalentEditProfileScreen({super.key});

  @override
  State<TalentEditProfileScreen> createState() =>
      _TalentEditProfileScreenState();
}

class _TalentEditProfileScreenState
    extends State<TalentEditProfileScreen> {

  final user = FirebaseAuth.instance.currentUser;

  final nameController = TextEditingController();
  final bioController = TextEditingController();
  final phoneController = TextEditingController();

  List<String> skills = [];
  List<String> languages = [];
  List<Map<String, dynamic>> portfolio = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .get();

    final data = doc.data() ?? {};

    nameController.text =
        data["fullName"] ?? data["username"] ?? "";

    bioController.text = data["bio"] ?? "";
    phoneController.text = data["phone"] ?? "";

    skills = List<String>.from(data["skills"] ?? []);
    languages = List<String>.from(data["languages"] ?? []);
    portfolio =
        List<Map<String, dynamic>>.from(data["portfolio"] ?? []);

    setState(() => isLoading = false);
  }

  // ================= SAVE =================
  Future<void> saveProfile() async {

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .update({

      "fullName": nameController.text.trim(),
      "bio": bioController.text.trim(),
      "phone": phoneController.text.trim(),

      "skills": skills,
      "languages": languages,
      "portfolio": portfolio,

      "updatedAt": FieldValue.serverTimestamp(),
    });

    Navigator.pop(context);
  }

  // ================= SKILLS =================
  Future<void> openSkillsSelector() async {

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AdvancedSkillsScreen(selectedSkills: skills),
      ),
    );

    if (result != null) {
      setState(() {
        skills = List<String>.from(result);
      });
    }
  }

  // ================= LANGUAGES =================
  Future<void> openLanguageSelector() async {

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            LanguageSelectorScreen(selectedLanguages: languages),
      ),
    );

    if (result != null) {
      setState(() {
        languages = List<String>.from(result);
      });
    }
  }

  // ================= PORTFOLIO =================
  void addPortfolio() {

    final title = TextEditingController();
    final link = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Work"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            TextField(
              controller: title,
              decoration:
                  const InputDecoration(labelText: "Title"),
            ),

            TextField(
              controller: link,
              decoration:
                  const InputDecoration(labelText: "Link"),
            ),
          ],
        ),
        actions: [

          TextButton(
            onPressed: () {

              if (title.text.isEmpty || link.text.isEmpty) return;

              setState(() {
                portfolio.add({
                  "title": title.text.trim(),
                  "link": link.text.trim(),
                });
              });

              Navigator.pop(context);
            },
            child: const Text("Add"),
          )
        ],
      ),
    );
  }

  Widget buildPortfolio() {

    if (portfolio.isEmpty) {
      return const Text("No portfolio added");
    }

    return Column(
      children: portfolio.map((item) {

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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item["title"] ?? ""),
                    Text(item["link"] ?? "",
                        style: const TextStyle(color: Colors.blue)),
                  ],
                ),
              ),

              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () {
                  setState(() => portfolio.remove(item));
                },
              )
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget buildInput(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(label,
            style: const TextStyle(fontWeight: FontWeight.bold)),

        const SizedBox(height: 6),

        TextField(
          controller: controller,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),

        const SizedBox(height: 16),
      ],
    );
  }

  // ================= SKILLS UI =================
  Widget buildSkillsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        const Text("Skills",
            style: TextStyle(fontWeight: FontWeight.bold)),

        const SizedBox(height: 10),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: skills.map((e) {
            return Chip(
              label: Text(e),
              backgroundColor: const Color(0xFFEFF3FF),
            );
          }).toList(),
        ),

        const SizedBox(height: 10),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: openSkillsSelector,
            child: const Text("Select Skills"),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  // ================= LANGUAGES UI =================
  Widget buildLanguagesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        const Text("Languages",
            style: TextStyle(fontWeight: FontWeight.bold)),

        const SizedBox(height: 10),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: languages.map((e) {
            return Chip(
              label: Text(e),
              backgroundColor: const Color(0xFFEFF3FF),
            );
          }).toList(),
        ),

        const SizedBox(height: 10),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: openLanguageSelector,
            child: const Text("Select Languages"),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),

      appBar: AppBar(
        title: const Text("Edit Profile"),
        backgroundColor: const Color(0xFF265DF5),
        actions: [
          TextButton(
            onPressed: saveProfile,
            child: const Text(
              "Save",
              style: TextStyle(color: Colors.white),
            ),
          )
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [

              buildInput("Full Name", nameController),
              buildInput("Phone", phoneController),
              buildInput("Bio", bioController),

              // 🔥 SELECTOR BASED SYSTEM
              buildSkillsSection(),
              buildLanguagesSection(),

              const SizedBox(height: 10),

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Portfolio",
                      style:
                          TextStyle(fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: addPortfolio,
                    child: const Text("Add"),
                  )
                ],
              ),

              buildPortfolio(),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}