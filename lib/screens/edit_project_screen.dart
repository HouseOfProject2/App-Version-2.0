import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditProjectScreen extends StatefulWidget {
  final Map<String, dynamic> project;

  const EditProjectScreen({super.key, required this.project});

  @override
  State<EditProjectScreen> createState() => _EditProjectScreenState();
}

class _EditProjectScreenState extends State<EditProjectScreen> {

  final _formKey = GlobalKey<FormState>();

  late TextEditingController titleController;
  late TextEditingController budgetController;
  late TextEditingController timeController;
  late TextEditingController shortController;
  late TextEditingController descriptionController;

  List<String> skills = [];
  List<String> languages = [];

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.project["title"]);
    budgetController = TextEditingController(text: widget.project["budget"].toString());
    timeController = TextEditingController(text: widget.project["time"]);
    shortController = TextEditingController(text: widget.project["short"]);
    descriptionController = TextEditingController(text: widget.project["description"]);

    skills = List<String>.from(widget.project["skills"] ?? []);
    languages = List<String>.from(widget.project["languages"] ?? []);
  }

  Future<void> updateProject() async {
    setState(() => isLoading = true);

    await FirebaseFirestore.instance
        .collection("projects")
        .doc(widget.project["id"])
        .update({
      "title": titleController.text.trim(),
      "budget": int.tryParse(budgetController.text) ?? 0,
      "time": timeController.text.trim(),
      "short": shortController.text.trim(),
      "description": descriptionController.text.trim(),
      "skills": skills,
      "languages": languages,
      "updatedAt": FieldValue.serverTimestamp(),
    });

    setState(() => isLoading = false);

    Navigator.pop(context, true);
  }

  Widget buildInput(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),

        const SizedBox(height: 6),

        TextField(
          controller: controller,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),

        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),

      appBar: AppBar(
        title: const Text("Edit Project"),
        backgroundColor: const Color(0xFF265DF5),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [

                buildInput("Title", titleController),
                buildInput("Budget", budgetController),
                buildInput("Time (e.g. 5 days)", timeController),
                buildInput("Overview", shortController),
                buildInput("Description", descriptionController),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : updateProject,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF265DF5),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Save Changes"),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}