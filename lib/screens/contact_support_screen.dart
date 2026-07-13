import 'package:flutter/material.dart';

class ContactSupportScreen extends StatelessWidget {
  const ContactSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: const Color(0xFF265DF5),
        elevation: 0,
        title: const Text(
          "Contact Support",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView( // ✅ FIX: SCROLL ADDED
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 10),

              const Text(
                "Thanks for being here 🙂",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                "Thank you for trusting, downloading and using this app. We understand that small bugs or issues may sometimes interrupt your experience, and we truly appreciate your patience while we continue improving the platform.",
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                "Contact Support",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                "Please email us at:",
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                "support@houseofprojectapp.com",
                style: TextStyle(
                  fontSize: 15,
                  color: Color(0xFF265DF5),
                  decoration: TextDecoration.underline,
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                "How to write your email",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                "• Mention your reason clearly in the subject\n"
                "• Describe your request or issue in the email body\n"
                "• You can write in Hindi, English, or any language\n"
                "• Our team will translate and respond accordingly",
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                "Account Deletion",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                "If you would like to delete your account and associated data, please follow the steps below:\n\n"
                "• Send an email from your registered email ID to support@houseofprojectapp.com\n"
                "• Use subject: Account Deletion Request\n"
                "• Mention your account details in the email body\n\n"
                "Our team will verify your request and permanently delete your account and associated data within 24–48 hours.",
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                "We’re building ahead",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                "We’re currently working on an AI-based support system to help prioritize and resolve queries faster.\n\n"
                "Until that is live, feel free to reach out via email. Let us know what you need from our end — we’ll make sure it gets addressed.",
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 40), // ✅ EXTRA SPACE FOR SAFE SCROLL
            ],
          ),
        ),
      ),
    );
  }
}