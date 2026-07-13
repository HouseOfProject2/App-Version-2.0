import 'package:flutter/material.dart';

class AdvancedSkillsScreen extends StatefulWidget {
  final List<String> selectedSkills;

  const AdvancedSkillsScreen({super.key, required this.selectedSkills});

  @override
  State<AdvancedSkillsScreen> createState() => _AdvancedSkillsScreenState();
}

class _AdvancedSkillsScreenState extends State<AdvancedSkillsScreen> {

  late List<String> selectedSkills;

  final Map<String, List<String>> skillCategories = {
    "Editing": [
      "Reel Editing",
      "Long-form Video Editing",
      "Podcast Editing",
      "Short-form Content Editing",
      "YouTube Video Editing",
      "Ad Video Editing",
      "Basic Color Correction",
      "Subtitle & Caption Editing",
    ],

    "Cinematography": [
      "Social Media Shoot",
      "Wedding Shoot",
      "Pre-Wedding Shoot",
      "Corporate Shoot",
      "Event Coverage",
      "Podcast Shoot",
      "Studio Shoot",
      "Product Shoot",
      "Lifestyle Shoot",
    ],

    "Writing": [
      "Script Writing",
      "Content Writing",
      "Ad Copywriting",
      "Social Media Captions",
      "YouTube Script Writing",
      "Podcast Script Writing",
      "Storytelling",
      "Brand Messaging",
    ],

    "Voiceover": [
      "Voiceover Recording",
      "Ad Voiceover",
      "Narration",
      "Podcast Voice",
      "Character Voice",
      "AI Voice Generation",
      "Voice Dubbing",
    ],

    "Strategy": [
      "Content Strategy",
      "Social Media Strategy",
      "Campaign Planning",
      "Brand Positioning",
      "Audience Targeting",
      "Growth Strategy",
      "Content Calendar Planning",
      "Trend Research",
    ],
  };

  @override
  void initState() {
    super.initState();
    selectedSkills = List<String>.from(widget.selectedSkills);
  }

  void toggleSkill(String skill) {
    setState(() {
      if (selectedSkills.contains(skill)) {
        selectedSkills.remove(skill);
      } else {
        selectedSkills.add(skill);
      }
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Skills"),
        backgroundColor: const Color(0xFF265DF5),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),

        children: skillCategories.entries.map((entry) {

          final category = entry.key;
          final skills = entry.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // 🔹 CATEGORY TITLE
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  category,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // 🔹 SKILLS CHIPS
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: skills.map((skill) {

                  final isSelected = selectedSkills.contains(skill);

                  return GestureDetector(
                    onTap: () => toggleSkill(skill),

                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),

                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF265DF5)
                            : const Color(0xFFEFF3FF),
                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: Text(
                        skill,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : Colors.black,
                        ),
                      ),
                    ),
                  );

                }).toList(),
              ),

              const SizedBox(height: 10),
            ],
          );

        }).toList(),
      ),

      // 🔥 SAVE BUTTON
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),

        child: SizedBox(
          height: 50,

          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF265DF5),
            ),

            onPressed: () {
              Navigator.pop(context, selectedSkills);
            },

            child: const Text(
              "Save Skills",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}