import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import 'forgot_password_screen.dart';
import 'create_account_screen.dart';
import 'explorer_home_screen.dart';
import 'talent_home_screen.dart';
import 'terms_and_conditions_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final loginController = TextEditingController();
  final passwordController = TextEditingController();

  bool showPassword = false;
  String? selectedRole;

  bool emailValid = true;
  bool phoneValid = true;

  bool isGoogleTCAcceptedLocal = false;

  bool validateEmail(String email){
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }

  bool validatePhone(String phone){
    return RegExp(r'^[0-9]{10}$').hasMatch(phone);
  }

  void login() async {

    String input = loginController.text.trim();
    String password = passwordController.text.trim();

    if(input.contains("@")){
      emailValid = validateEmail(input);
      phoneValid = true;
    } else {
      phoneValid = validatePhone(input);
      emailValid = true;
    }

    setState(() {});

    if(!emailValid || !phoneValid) return;

    if(selectedRole == null){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select Explorer or Talent")),
      );
      return;
    }

    if (password.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Password must be at least 8 characters"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: input,
        password: password,
      );

      await FirebaseFirestore.instance
          .collection("users")
          .doc(cred.user!.uid)
          .set({
        "activeRole": selectedRole,
      }, SetOptions(merge: true));

      navigateUser(selectedRole!);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Login Failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> openTerms() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const TermsAndConditionsScreen(),
      ),
    );
  }

  void googleLogin() async {

    try {

      final GoogleSignIn googleSignIn = GoogleSignIn();
      await googleSignIn.signOut();

      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final cred = await FirebaseAuth.instance
          .signInWithCredential(credential);

      final uid = cred.user!.uid;

      final userRef =
          FirebaseFirestore.instance.collection("users").doc(uid);

      final doc = await userRef.get();

      if (doc.exists) {

        final data = doc.data() ?? {};
        final dbRole = data["activeRole"];
        final isComplete = data["isProfileComplete"] ?? false;

        if (selectedRole != null && dbRole != null && selectedRole != dbRole) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "This account is registered as ${dbRole.toString().toUpperCase()}",
              ),
            ),
          );
          return;
        }

        if (!isComplete) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const CreateAccountScreen(),
            ),
          );
          return;
        }

        if (dbRole == "explorer") {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => const ExplorerHomeScreen(),
            ),
            (route) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => const TalentHomeScreen(),
            ),
            (route) => false,
          );
        }

        return;
      }

      if (selectedRole == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Please select Explorer or Talent first"),
          ),
        );
        return;
      }

      await userRef.set({
        "id": uid,
        "email": cred.user!.email ?? "",
        "activeRole": selectedRole,
        "username": cred.user!.displayName ?? "",
        "profileImage": cred.user!.photoURL ?? "",
        "skills": [],
        "languages": [],
        "isProfileComplete": false,
        "createdAt": FieldValue.serverTimestamp(),
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const CreateAccountScreen(),
        ),
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Google login failed: $e")),
      );
    }
  }

  void navigateUser(String role){
    if(role == "explorer"){
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const ExplorerHomeScreen(),
        ),
        (route) => false,
      );
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const TalentHomeScreen(),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [

          /// 🔥 FIXED HEADER
          AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 40,
                left: 24,
                right: 24,
                bottom: 30,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF1A4ED8),
                    Color(0xFF265DF5),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [

                  Text(
                    "House of Projects",
                    style: TextStyle(
                      fontSize:30,
                      fontWeight:FontWeight.bold,
                      color:Colors.white,
                    ),
                  ),

                  SizedBox(height:6),

                  Text(
                    "Find the Right Talent for the Right Project",
                    style: TextStyle(color:Colors.white70),
                  ),
                ],
              ),
            ),
          ),

          /// REST SAME
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal:24),
              children: [

                const SizedBox(height:30),

                const Text("Login As",
                    style: TextStyle(fontSize:16,fontWeight:FontWeight.w600)),

                const SizedBox(height:10),

                Row(
                  children: [

                    Expanded(
                      child: GestureDetector(
                        onTap:(){ setState(() { selectedRole="explorer"; }); },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical:14),
                          decoration: BoxDecoration(
                            color:selectedRole=="explorer"
                                ? const Color(0xFF265DF5)
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text("Explorer",
                              style: TextStyle(
                                color: selectedRole=="explorer"
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width:10),

                    Expanded(
                      child: GestureDetector(
                        onTap:(){ setState(() { selectedRole="talent"; }); },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical:14),
                          decoration: BoxDecoration(
                            color:selectedRole=="talent"
                                ? const Color(0xFF265DF5)
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text("Talent",
                              style: TextStyle(
                                color: selectedRole=="talent"
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height:30),

                TextField(
                  controller: loginController,
                  decoration: const InputDecoration(
                    labelText:"Email or Phone",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height:20),

                TextField(
                  controller: passwordController,
                  obscureText: !showPassword,
                  decoration: InputDecoration(
                    labelText:"Password",
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        showPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed:(){
                        setState(() {
                          showPassword=!showPassword;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height:20),

                SizedBox(
                  height:50,
                  child: ElevatedButton(
                    onPressed: selectedRole == null ? null : login,
                    child: const Text("Login"),
                  ),
                ),

                const SizedBox(height:25),

                const Center(child:Text("or")),

                const SizedBox(height:20),

                Row(
                  children: [
                    Checkbox(
                      value: isGoogleTCAcceptedLocal,
                      onChanged: (val) {
                        setState(() {
                          isGoogleTCAcceptedLocal = val ?? false;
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
                          const Text(" to continue with Google"),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height:10),

                SizedBox(
                  height:50,
                  child: OutlinedButton(
                    onPressed: (!isGoogleTCAcceptedLocal)
                        ? null
                        : googleLogin,
                    child: const Text("Continue with Google"),
                  ),
                ),

                const SizedBox(height:20),

                Center(
                  child: TextButton(
                    onPressed:(){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:(context)=>const CreateAccountScreen(),
                        ),
                      );
                    },
                    child: const Text("Create an account"),
                  ),
                ),

                const SizedBox(height:40),
              ],
            ),
          )
        ],
      ),
    );
  }
}