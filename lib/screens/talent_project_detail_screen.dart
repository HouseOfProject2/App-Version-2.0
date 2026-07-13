import 'package:flutter/material.dart';
import 'talent_send_offer_sheet.dart';

class TalentProjectDetailScreen extends StatelessWidget {

  final Map<String, dynamic> project;

  const TalentProjectDetailScreen({
    super.key,
    required this.project,
  });

  @override
  Widget build(BuildContext context) {

    final budget = project["budget"] is int
        ? project["budget"]
        : int.tryParse(project["budget"].toString()) ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Project Details"),
        backgroundColor: const Color(0xFF265DF5),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 🔵 TITLE
            Text(
              project["title"]?.toString() ?? "",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            // 💰 BUDGET (FIXED)
            Text(
              "₹ $budget",
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 4),

            // ⏱ TIME
            Text(
              project["time"]?.toString() ?? "",
              style: const TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 12),

            // 📝 DESCRIPTION
            Text(
              project["description"]?.toString() ?? "",
            ),

            const SizedBox(height: 12),

            // 🧠 SKILLS
            Wrap(
              spacing: 6,
              children: (project["skills"] as List? ?? [])
                  .map((e) => Chip(label: Text(e.toString())))
                  .toList(),
            ),

            const SizedBox(height: 12),

            // 🌍 LANGUAGES
            Wrap(
              spacing: 6,
              children: (project["languages"] as List? ?? [])
                  .map((e) => Chip(label: Text(e.toString())))
                  .toList(),
            ),

            const Spacer(),

            // 🔥 SEND OFFER BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF265DF5),
                ),
                onPressed: () {

                  final projectId =
                      project["id"] ?? project["docId"];

                  if (projectId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Project ID missing"),
                      ),
                    );
                    return;
                  }

                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => TalentSendOfferSheet(
                      projectId: projectId.toString(),
                      projectBudget: budget, // 🔥 SAFE INT
                    ),
                  );
                },
                child: const Text(
                  "Send Offer",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}