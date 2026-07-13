import 'package:flutter/material.dart';

class LanguageSelectorScreen extends StatefulWidget {
  final List<String> selectedLanguages;

  const LanguageSelectorScreen({super.key, required this.selectedLanguages});

  @override
  State<LanguageSelectorScreen> createState() => _LanguageSelectorScreenState();
}

class _LanguageSelectorScreenState extends State<LanguageSelectorScreen> {

  List<String> languages = [
    "English",
    "Hindi",
    "Hinglish",
    "Tamil",
    "Telugu",
    "Bengali",
    "Marathi",
    "Punjabi",
    "Gujarati",
    "Malayalam",
    "Kannada",
    "Spanish",
    "French",
    "German",
    "Portuguese",
    "Arabic",
    "Russian",
    "Mandarin",
    "Japanese",
    "Korean"
  ];

  List<String> selected = [];

  @override
  void initState() {
    selected = List.from(widget.selectedLanguages);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Select Languages"),
      ),

      body: ListView(

        children: languages.map((language) {

          return CheckboxListTile(

            title: Text(language),

            value: selected.contains(language),

            onChanged: (value) {

              setState(() {

                if (value == true) {
                  selected.add(language);
                } else {
                  selected.remove(language);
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