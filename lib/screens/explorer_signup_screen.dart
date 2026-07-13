import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'terms_and_conditions_screen.dart';
import 'explorer_home_screen.dart';

class ExplorerSignupScreen extends StatefulWidget {
  const ExplorerSignupScreen({super.key});

  @override
  State<ExplorerSignupScreen> createState() => _ExplorerSignupScreenState();
}

class _ExplorerSignupScreenState extends State<ExplorerSignupScreen> {

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool showPassword = false;
  bool showConfirm = false;

  bool emailValid = false;
  bool phoneValid = false;
  bool passwordsMatch = false;
  bool passwordStrong = false;

  bool acceptedTerms = false;

  bool validateEmail(String email){
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }

  bool validatePhone(String phone){
    return RegExp(r'^[0-9]{10}$').hasMatch(phone);
  }

  bool isValidPassword(String password) {
    return password.length >= 8;
  }

  int getPasswordStrength(String password) {
    if (password.length < 8) return 0;

    int strength = 50;

    if (RegExp(r'[A-Z]').hasMatch(password)) {
      strength += 20;
    }

    if (RegExp(r'[!@#\$&*~]').hasMatch(password)) {
      strength += 20;
    }

    if (RegExp(r'[0-9]').hasMatch(password)) {
      strength += 10;
    }

    return strength.clamp(0, 100);
  }

  Color getStrengthColor(int strength) {
    if (strength < 50) return Colors.red;
    if (strength < 80) return Colors.orange;
    return Colors.green;
  }

  void validateForm(){
    setState(() {
      emailValid = validateEmail(emailController.text);
      phoneValid = validatePhone(phoneController.text);
      passwordStrong = isValidPassword(passwordController.text);
      passwordsMatch =
          passwordController.text ==
              confirmController.text &&
          passwordController.text.isNotEmpty;
    });
  }

  bool formValid(){
    return nameController.text.isNotEmpty &&
        emailValid &&
        phoneValid &&
        passwordStrong &&
        passwordsMatch &&
        acceptedTerms;
  }

  Future<void> openTerms() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const TermsAndConditionsScreen(),
      ),
    );
  }

  Widget label(String text){
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const Text(
          " *",
          style: TextStyle(color: Colors.red),
        ),
      ],
    );
  }

  /// ✅ FIXED FUNCTION (ONLY LOGIC UPDATED)
  Future<void> createAccount() async {

    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    try {

      User? currentUser = FirebaseAuth.instance.currentUser;

      String uid;

      /// ✅ GOOGLE USER FLOW (NO NEW ACCOUNT)
      if (currentUser != null) {
        uid = currentUser.uid;
      } else {
        /// ✅ EMAIL SIGNUP
        UserCredential userCredential =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        uid = userCredential.user!.uid;
      }

      /// ✅ ALWAYS WRITE TO SAME UID (NO DUPLICATES)
      await FirebaseFirestore.instance.collection("users").doc(uid).set({
        "id": uid,
        "email": email,
        "roles": ["explorer"],
        "activeRole": "explorer",
        "username": nameController.text.trim(),
        "phone": phoneController.text.trim(),
        "bio": "",
        "skills": [],
        "languages": [],
        "portfolio": [],
        "compassionScore": 0,
        "totalReviews": 0,
        "isProfileComplete": true,
      }, SetOptions(merge: true));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Account created successfully"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const ExplorerHomeScreen(),
        ),
      );

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Signup Failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context){

    return Scaffold(

      appBar: AppBar(
        title: const Text("Explorer Account"),
      ),

      body: ListView(
        padding: const EdgeInsets.all(24),

        children: [

          label("Full Name"),
          TextField(
            controller: nameController,
            onChanged: (_)=>validateForm(),
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height:20),

          label("Email"),
          TextField(
            controller: emailController,
            onChanged: (_)=>validateForm(),
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              errorText: emailController.text.isEmpty
                  ? null
                  : emailValid
                  ? null
                  : "Invalid email format",
            ),
          ),

          const SizedBox(height:20),

          label("Phone Number"),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly
            ],
            maxLength: 10,
            onChanged: (_)=>validateForm(),
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              errorText: phoneController.text.isEmpty
                  ? null
                  : phoneValid
                  ? null
                  : "Enter valid 10 digit phone number",
            ),
          ),

          const SizedBox(height:20),

          label("Password"),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: passwordController,
                obscureText: !showPassword,
                onChanged: (_)=>validateForm(),
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  errorText: passwordController.text.isEmpty
                      ? null
                      : passwordStrong
                          ? null
                          : "Minimum 8 characters required",
                  suffixIcon: IconButton(
                    icon: Icon(
                      showPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: (){
                      setState(() {
                        showPassword = !showPassword;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height:8),

              Builder(
                builder: (_) {
                  int strength = getPasswordStrength(passwordController.text);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LinearProgressIndicator(
                        value: strength / 100,
                        minHeight: 6,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: AlwaysStoppedAnimation(
                            getStrengthColor(strength)),
                      ),
                      const SizedBox(height:4),
                      Text(
                        strength < 50
                            ? "Weak password"
                            : strength < 80
                                ? "Medium password"
                                : "Strong password",
                        style: TextStyle(
                          fontSize: 12,
                          color: getStrengthColor(strength),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),

          const SizedBox(height:20),

          label("Confirm Password"),
          TextField(
            controller: confirmController,
            obscureText: !showConfirm,
            onChanged: (_)=>validateForm(),
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              errorText: confirmController.text.isEmpty
                  ? null
                  : passwordsMatch
                  ? null
                  : "Passwords do not match",
            ),
          ),

          const SizedBox(height:30),

          Row(
            children: [
              Checkbox(
                value: acceptedTerms,
                onChanged: (value){
                  setState(() {
                    acceptedTerms = value!;
                  });
                },
              ),
              Expanded(
                child: Wrap(
                  children: [
                    const Text("I agree to "),
                    GestureDetector(
                      onTap: openTerms,
                      child: const Text(
                        "Terms & Conditions",
                        style: TextStyle(
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),

          const SizedBox(height:30),

          SizedBox(
            height:50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF265DF5),
              ),
              onPressed: formValid()
                  ? createAccount
                  : null,
              child: const Text(
                "Create Explorer Account",
                style: TextStyle(color:Colors.white),
              ),
            ),
          ),

        ],
      ),
    );
  }
}