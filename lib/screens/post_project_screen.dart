import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'advanced_skills_screen.dart';
import 'language_selector_screen.dart';
import 'explorer_home_screen.dart';

class PostProjectScreen extends StatefulWidget {
  final bool isEdit;
  final Map<String, dynamic>? projectData;

  const PostProjectScreen({
    super.key,
    this.isEdit = false,
    this.projectData,
  });

  @override
  State<PostProjectScreen> createState() => _PostProjectScreenState();
}

class _PostProjectScreenState extends State<PostProjectScreen> {

  final titleController = TextEditingController();
  final shortController = TextEditingController();
  final descController = TextEditingController();
  final budgetController = TextEditingController();
  final customDaysController = TextEditingController();

  List<String> selectedSkills = [];
  List<String> selectedLanguages = [];
  List<String> selectedPlatforms = [];

  bool confirmPost = false;

  String? selectedTimeline;

  final List<String> days = [
    "1 day","2 days","3 days","5 days","7 days",
    "15 days","1 month","1 month+","Custom"
  ];

  @override
  void initState() {
    super.initState();

    if(widget.isEdit && widget.projectData != null){
      final data = widget.projectData!;

      titleController.text = data["title"] ?? "";
      shortController.text = data["short"] ?? "";
      descController.text = data["description"] ?? "";
      budgetController.text = (data["budget"] ?? "").toString();

      selectedSkills = List<String>.from(data["skills"] ?? []);
      selectedLanguages = List<String>.from(data["languages"] ?? []);
      selectedPlatforms = List<String>.from(data["platforms"] ?? []);

      selectedTimeline = data["time"] ?? "3 days";
    }
  }

  // ================= SUBMIT =================
  Future<void> submit() async {

    if(!validateForm()){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    String finalTimeline = selectedTimeline == "Custom"
        ? "${customDaysController.text.trim()} days"
        : selectedTimeline!;

    final user = FirebaseAuth.instance.currentUser;
    if(user == null) return;

    final data = {
      "userId": user.uid,
      "title": titleController.text.trim(),
      "short": shortController.text.trim(),
      "description": descController.text.trim(),
      "budget": int.parse(budgetController.text.trim()),
      "time": finalTimeline,
      "skills": selectedSkills,
      "languages": selectedLanguages,
      "platforms": selectedPlatforms,
      "updatedAt": FieldValue.serverTimestamp(),
    };

    if(widget.isEdit){
      await FirebaseFirestore.instance
          .collection("projects")
          .doc(widget.projectData!["id"])
          .update(data);
    } else {
      data["createdAt"] = FieldValue.serverTimestamp();
      await FirebaseFirestore.instance
          .collection("projects")
          .add(data);
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const ExplorerHomeScreen()),
      (route) => false,
    );
  }

  bool validateForm(){
    return titleController.text.isNotEmpty &&
        shortController.text.isNotEmpty &&
        descController.text.isNotEmpty &&
        budgetController.text.isNotEmpty &&
        selectedSkills.isNotEmpty &&
        selectedLanguages.isNotEmpty &&
        selectedTimeline != null &&
        confirmPost;
  }

  // ================= BUILD =================
  @override
  Widget build(BuildContext context) {

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          TextField(
            controller: titleController,
            decoration: const InputDecoration(
              labelText: "Project Name",
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: shortController,
            decoration: const InputDecoration(
              labelText: "Short Description",
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 16),

          const Text("Select Skills"),

          Wrap(
            spacing: 8,
            children: selectedSkills
                .map((e) => Chip(label: Text(e)))
                .toList(),
          ),

          TextButton(
            onPressed: openSkills,
            child: const Text("Choose Skills"),
          ),

          const SizedBox(height: 16),

          const Text("Select Languages"),

          Wrap(
            spacing: 8,
            children: selectedLanguages
                .map((e) => Chip(label: Text(e)))
                .toList(),
          ),

          TextButton(
            onPressed: openLanguages,
            child: const Text("Choose Languages"),
          ),

          const SizedBox(height: 16),

          DropdownButtonFormField(
            value: selectedTimeline,
            items: days.map((e)=>DropdownMenuItem(
              value:e,
              child:Text(e),
            )).toList(),
            onChanged:(v){
              setState(() {
                selectedTimeline = v;
              });
            },
            decoration: const InputDecoration(
              labelText: "Timeline",
              border: OutlineInputBorder(),
            ),
          ),

          if(selectedTimeline == "Custom")
            Padding(
              padding: const EdgeInsets.only(top:10),
              child: TextField(
                controller: customDaysController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Enter days",
                  border: OutlineInputBorder(),
                ),
              ),
            ),

          const SizedBox(height: 16),

          TextField(
            controller: descController,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: "Description",
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: budgetController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Budget",
              prefixText: "₹ ",
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 20),

          CheckboxListTile(
            value: confirmPost,
            title: const Text("Confirm project details"),
            onChanged:(v){
              setState(() {
                confirmPost = v!;
              });
            },
          ),

          const SizedBox(height: 10),

          SizedBox(
            height:50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF265DF5),
              ),
              onPressed: submit,
              child: Text(
                widget.isEdit ? "Update Project" : "Post Project",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> openSkills() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdvancedSkillsScreen(selectedSkills: selectedSkills),
      ),
    );

    if(result != null){
      setState(() {
        selectedSkills = List<String>.from(result);
      });
    }
  }

  Future<void> openLanguages() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LanguageSelectorScreen(selectedLanguages: selectedLanguages),
      ),
    );

    if(result != null){
      setState(() {
        selectedLanguages = List<String>.from(result);
      });
    }
  }
}