import 'package:flutter/material.dart';

class TermsAndConditionsScreen extends StatefulWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  State<TermsAndConditionsScreen> createState() =>
      _TermsAndConditionsScreenState();
}

class _TermsAndConditionsScreenState extends State<TermsAndConditionsScreen> {

  final ScrollController scrollController = ScrollController();
  bool reachedBottom = false;

  @override
  void initState() {
    super.initState();

    scrollController.addListener(() {
      if(scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 50){

        setState(() {
          reachedBottom = true;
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
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),

              child: const Text(
"""
HOUSE OF PROJECTS — TERMS OF SERVICE & USER AGREEMENT

1. INTRODUCTION & ACCEPTANCE  
This platform acts solely as a technology intermediary connecting users.  
By using this app, you agree to be legally bound by these Terms.

---

2. PLATFORM NATURE  
The App does NOT:
- Control user behavior  
- Guarantee outcomes  
- Act as a party in any transaction  

---

3. USER RESPONSIBILITY  
You are fully responsible for:
- Your actions  
- Your communications  
- Any agreements or payments  

All interactions are at your own risk.

---

4. NO LIABILITY  
The App is NOT liable for:

- Fraud, scams, or misrepresentation  
- Financial loss or damages  
- User disputes  
- Data loss or service interruptions  

---

5. USER AUTHENTICITY DISCLAIMER  
We do not verify:
- User identities  
- Profile accuracy  
- Intentions  

---

6. DATA USAGE  
Your data may be used to:
- Improve platform experience  
- Enable matching  
- Support system functionality  

---

7. USER CONDUCT  
You must not:
- Misrepresent identity  
- Engage in illegal activities  
- Harm or exploit other users  

---

8. LIMITATION OF LIABILITY  
We are not responsible for:
- Loss of revenue  
- Failed agreements  
- User-to-user conflicts  

---

9. ACCOUNT ACTIONS  
We may suspend or terminate accounts if:
- Terms are violated  
- Suspicious activity is detected  

---

10. FINAL AGREEMENT  

By clicking “I Have Read the Terms”:

- You confirm you have read and understood all Terms  
- You accept full responsibility for your actions  
- You acknowledge all risks  
- This action is legally binding and considered as your virtual signature  

---

IMPORTANT:  
If you do not agree, you must not continue using the platform.
""",
                style: TextStyle(
                  fontSize: 16,
                  height: 1.6,
                  fontFamily: 'Times New Roman', // ✅ doc feel
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),

            child: SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF265DF5),
                ),

                onPressed: reachedBottom
                    ? () {
                        Navigator.pop(context, true);
                      }
                    : null,

                child: const Text(
                  "I Have Read the Terms",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),

        ],
      ),
    );
  }
}