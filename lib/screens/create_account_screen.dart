import 'package:flutter/material.dart';
import 'explorer_signup_screen.dart';
import 'talent_signup_screen.dart';

class CreateAccountScreen extends StatelessWidget {
  const CreateAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text("Create Account"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const Text(
              "Welcome to the House of Projects 🏡",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize:26,
                fontWeight:FontWeight.bold,
              ),
            ),

            const SizedBox(height:40),

            SizedBox(
              width: double.infinity,
              height:60,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF265DF5),
                ),

                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const ExplorerSignupScreen(),
                    ),
                  );
                },

                child: const Text(
                  "Explorer 🧭",
                  style: TextStyle(
                    fontSize:18,
                    fontWeight:FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height:20),

            SizedBox(
              width: double.infinity,
              height:60,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF265DF5),
                ),

                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const TalentSignupScreen(),
                    ),
                  );
                },

                child: const Text(
                  "Talent 🎨",
                  style: TextStyle(
                    fontSize:18,
                    fontWeight:FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}