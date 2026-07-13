import 'package:flutter/material.dart';

class LoginTermsScreen extends StatefulWidget {
  final VoidCallback onAccepted;

  const LoginTermsScreen({super.key, required this.onAccepted});

  @override
  State<LoginTermsScreen> createState() => _LoginTermsScreenState();
}

class _LoginTermsScreenState extends State<LoginTermsScreen> {

  final ScrollController _scrollController = ScrollController();

  bool isScrolledToBottom = false;
  bool isChecked = false;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 20) {
        setState(() {
          isScrolledToBottom = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text("Terms & Conditions"),
        backgroundColor: const Color(0xFF265DF5),
      ),

      body: Column(
        children: [

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                controller: _scrollController,
                child: const Text(
"""
HOUSE OF PROJECTS — TERMS OF SERVICE & USER AGREEMENT

1. INTRODUCTION & ACCEPTANCE  
This platform acts solely as a technology intermediary connecting users.  
By proceeding, you agree to be legally bound by these Terms.

You MUST scroll fully and click “I Agree” to continue.  
This action constitutes a legally binding and virtually signed agreement.

---

2. PLATFORM NATURE  
The App does NOT:
- Control user behavior  
- Guarantee outcomes  
- Act as a party in any transaction  

All interactions are strictly between users.

---

3. USER RESPONSIBILITY  
You are fully responsible for:
- Your actions  
- Your communications  
- Any agreements or payments  

All interactions are at your own risk.

---

4. NO LIABILITY  
The App, its founders, developers, and affiliates are NOT liable for:

- Fraud, scams, or misrepresentation  
- Financial loss or damages  
- User disputes  
- Data loss or service interruptions  

You agree to use the platform at your own risk.

---

5. USER AUTHENTICITY DISCLAIMER  
We do not verify:
- User identities  
- Profile accuracy  
- Intentions  

You must independently evaluate every interaction.

---

6. GOOGLE LOGIN & DATA USAGE  
By continuing with Google Sign-In, you explicitly agree that:

- Your name, email, and profile image may be collected  
- Data may be stored on Google Firebase infrastructure  
- Third-party services (Google) may process your data  

The App is NOT responsible for third-party systems.

---

7. DATA SECURITY  
We implement reasonable safeguards, however:

- No system is 100% secure  
- We do not guarantee protection from breaches  

Use is at your own risk.

---

8. USER CONDUCT  
You agree NOT to:

- Misrepresent identity  
- Engage in illegal activities  
- Harm or exploit other users  

Violation may result in account suspension.

---

9. LIMITATION OF LIABILITY  
To the fullest extent permitted by law, the App shall not be liable for:

- Indirect or consequential damages  
- Loss of revenue, data, or opportunity  
- Any disputes between users  

---

10. INDEMNIFICATION  
You agree to protect and hold harmless the App, its owners, and team from:

- Any claims arising from your use  
- Any disputes or violations  

---

11. ACCOUNT TERMINATION  
We may suspend or terminate accounts without notice if:

- Terms are violated  
- Suspicious activity is detected  

---

12. GOVERNING LAW  
These Terms are governed by the laws of India, jurisdiction Delhi.

---

13. FINAL ACKNOWLEDGEMENT  

By clicking “I Agree to Terms and Conditions”:

- You confirm you have read and understood all Terms  
- You accept full responsibility for your actions  
- You acknowledge all risks  
- You agree that this action is legally binding and considered as your virtual signature  

---

IMPORTANT:  
If you do not agree, you must discontinue use immediately.

(Scroll to bottom to enable acceptance)
""",
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [

                Row(
                  children: [
                    Checkbox(
                      value: isChecked,
                      onChanged: isScrolledToBottom
                          ? (val) {
                              setState(() {
                                isChecked = val ?? false;
                              });
                            }
                          : null,
                    ),
                    const Expanded(
                      child: Text("I agree to the Terms & Conditions"),
                    )
                  ],
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF265DF5),
                    ),
                    onPressed: (isChecked && isScrolledToBottom)
                        ? () {
                            widget.onAccepted();
                            Navigator.pop(context);
                          }
                        : null,
                    child: const Text(
                      "Continue",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}