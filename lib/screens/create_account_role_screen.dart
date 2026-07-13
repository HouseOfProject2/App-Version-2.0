import 'package:flutter/material.dart';
import 'welcome_screen.dart';

class CreateAccountRoleScreen extends StatelessWidget {
  const CreateAccountRoleScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFF265DF5),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              const Text(
                "Welcome to the\nHouse of Projects 🏡",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "In this house people come from around the world.\n\nSome are explorers looking for talent.\nSome are talents looking for the right projects.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 50),

              // Explorer Button
              SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton(

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF265DF5),
                  ),

                  onPressed: () {

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const WelcomeScreen(role: "explorer"),
                      ),
                    );

                  },

                  child: const Text(
                    "I am an Explorer 🧭",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Talent Button
              SizedBox(
                width: double.infinity,
                height: 55,

                child: OutlinedButton(

                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white),
                    foregroundColor: Colors.white,
                  ),

                  onPressed: () {

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const WelcomeScreen(role: "talent"),
                      ),
                    );

                  },

                  child: const Text(
                    "I am a Talent 🎨",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              const Text(
                "Choose how you'd like to enter the House.",
                style: TextStyle(
                  color: Colors.white60,
                ),
              )

            ],
          ),
        ),
      ),
    );
  }
}