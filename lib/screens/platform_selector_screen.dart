import 'package:flutter/material.dart';

class PlatformSelectorScreen extends StatefulWidget {
  final List<String> selectedPlatforms;

  const PlatformSelectorScreen({super.key, required this.selectedPlatforms});

  @override
  State<PlatformSelectorScreen> createState() => _PlatformSelectorScreenState();
}

class _PlatformSelectorScreenState extends State<PlatformSelectorScreen> {

  List<String> platforms = [
    "Instagram",
    "YouTube",
    "TikTok",
    "LinkedIn",
    "Podcast",
    "Advertisement",
    "Website"
  ];

  List<String> selected = [];

  @override
  void initState() {
    selected = List.from(widget.selectedPlatforms);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Select Platform"),
      ),

      body: ListView(

        children: platforms.map((platform) {

          return CheckboxListTile(

            title: Text(platform),

            value: selected.contains(platform),

            onChanged: (value) {

              setState(() {

                if (value == true) {
                  selected.add(platform);
                } else {
                  selected.remove(platform);
                }

              });

            },

          );

        }).toList(),

      ),

      bottomNavigationBar: Padding(

        padding: const EdgeInsets.all(12),

        child: ElevatedButton(

          onPressed: () {
            Navigator.pop(context, selected);
          },

          child: const Text("Done"),

        ),

      ),

    );
  }
}