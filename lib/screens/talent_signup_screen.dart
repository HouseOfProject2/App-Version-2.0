import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'advanced_skills_screen.dart';
import 'language_selector_screen.dart';
import 'terms_and_conditions_screen.dart';
import 'talent_home_screen.dart';

class TalentSignupScreen extends StatefulWidget {
  const TalentSignupScreen({super.key});

  @override
  State<TalentSignupScreen> createState() =>
      _TalentSignupScreenState();
}

class _TalentSignupScreenState
    extends State<TalentSignupScreen> {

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

  List<String> selectedLanguages = [];
  List<String> selectedSkills = [];

  bool validateEmail(String email) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }

  bool validatePhone(String phone) {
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

  void validateForm() {
    setState(() {
      emailValid = validateEmail(emailController.text);
      phoneValid = validatePhone(phoneController.text);
      passwordStrong =
          isValidPassword(passwordController.text);
      passwordsMatch =
          passwordController.text ==
              confirmController.text &&
          passwordController.text.isNotEmpty;
    });
  }

  bool formValid() {
    return nameController.text.isNotEmpty &&
        emailValid &&
        phoneValid &&
        passwordStrong &&
        passwordsMatch &&
        selectedLanguages.isNotEmpty &&
        selectedSkills.isNotEmpty &&
        acceptedTerms;
  }

  Widget chipList(List<String> items) {
    if (items.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: items
            .map((e) => Chip(
                  label: Text(e),
                  backgroundColor:
                      const Color(0xFFEFF3FF),
                ))
            .toList(),
      ),
    );
  }

  Future<void> openLanguages() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LanguageSelectorScreen(
          selectedLanguages: selectedLanguages,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        selectedLanguages =
            List<String>.from(result);
      });
    }
  }

  Future<void> openSkills() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdvancedSkillsScreen(
          selectedSkills: selectedSkills,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        selectedSkills =
            List<String>.from(result);
      });
    }
  }

  Future<void> openTerms() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const TermsAndConditionsScreen(),
      ),
    );
  }

  Widget label(String text) {
    return Row(
      children: [
        Text(text,
            style:
                const TextStyle(fontWeight: FontWeight.w600)),
        const Text(" *",
            style: TextStyle(color: Colors.red)),
      ],
    );
  }

  /// ✅ FIXED FUNCTION
  Future<void> createAccount() async {

    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    try {

      User? currentUser = FirebaseAuth.instance.currentUser;

      String uid;

      if (currentUser != null) {
        /// GOOGLE USER
        uid = currentUser.uid;
      } else {
        /// EMAIL SIGNUP
        UserCredential userCredential =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        uid = userCredential.user!.uid;
      }

      await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .set({
        "id": uid,
        "email": email,
        "roles": ["talent"],
        "activeRole": "talent",
        "username": nameController.text.trim(),
        "phone": phoneController.text.trim(),
        "skills": selectedSkills,
        "languages": selectedLanguages,
        "bio": "",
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
          builder: (_) => const TalentHomeScreen(),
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
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Talent Account"),
      ),

      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [

          label("Full Name"),
          TextField(
            controller: nameController,
            onChanged: (_) => validateForm(),
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 20),

          label("Email"),
          TextField(
            controller: emailController,
            onChanged: (_) => validateForm(),
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              errorText: emailController.text.isEmpty
                  ? null
                  : emailValid
                      ? null
                      : "Invalid email",
            ),
          ),

          const SizedBox(height: 20),

          label("Phone"),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly
            ],
            maxLength: 10,
            onChanged: (_) => validateForm(),
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              errorText: phoneController.text.isEmpty
                  ? null
                  : phoneValid
                      ? null
                      : "Invalid phone",
            ),
          ),

          const SizedBox(height: 20),

          label("Password"),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: passwordController,
                obscureText: !showPassword,
                onChanged: (_) => validateForm(),
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  errorText: passwordController.text.isEmpty
                      ? null
                      : passwordStrong
                          ? null
                          : "Minimum 8 characters required",
                  suffixIcon: IconButton(
                    icon: Icon(showPassword
                        ? Icons.visibility
                        : Icons.visibility_off),
                    onPressed: () {
                      setState(() {
                        showPassword = !showPassword;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 8),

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
                      const SizedBox(height: 4),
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

          const SizedBox(height: 20),

          label("Confirm Password"),
          TextField(
            controller: confirmController,
            obscureText: !showConfirm,
            onChanged: (_) => validateForm(),
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              errorText: confirmController.text.isEmpty
                  ? null
                  : passwordsMatch
                      ? null
                      : "Passwords mismatch",
              suffixIcon: IconButton(
                icon: Icon(showConfirm
                    ? Icons.visibility
                    : Icons.visibility_off),
                onPressed: () {
                  setState(() {
                    showConfirm = !showConfirm;
                  });
                },
              ),
            ),
          ),

          const SizedBox(height: 30),

          label("Languages"),
          ListTile(
            title: const Text("Select Languages"),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: openLanguages,
          ),
          chipList(selectedLanguages),

          const SizedBox(height: 20),

          label("Skills"),
          ListTile(
            title: const Text("Select Skills"),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: openSkills,
          ),
          chipList(selectedSkills),

          const SizedBox(height: 30),

          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Checkbox(
                value: acceptedTerms,
                onChanged: (v) {
                  setState(() {
                    acceptedTerms = v!;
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
              ),
            ],
          ),

          const SizedBox(height: 30),

          SizedBox(
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF265DF5),
              ),
              onPressed:
                  formValid() ? createAccount : null,
              child: const Text(
                "Create Account",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}