import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'dart:async';

import 'firebase_options.dart';
import 'theme/app_theme.dart';

import 'services/fix_messages.dart';

import 'screens/login_screen.dart';
import 'screens/explorer_home_screen.dart';
import 'screens/talent_home_screen.dart';
import 'screens/create_account_role_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FlutterError.onError =
      FirebaseCrashlytics.instance.recordFlutterFatalError;

  runZonedGuarded<Future<void>>(() async {
    runApp(const MyApp());
  }, (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  });
}

class NoStretchScrollBehavior extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  @override
  void initState() {
    super.initState();
    _safeStartupTasks();
  }

  Future<void> _safeStartupTasks() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      // 🔥 IMPORTANT FIX:
      // Run WITHOUT blocking app start
      _runFixMessagesSafely();

    } catch (e, stack) {
      FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
    }
  }

  void _runFixMessagesSafely() {
    // Non-blocking execution
    Future.microtask(() async {
      try {
        await fixMessages(); // ✅ YOUR ORIGINAL LOGIC (UNCHANGED)
      } catch (e, stack) {
        FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'House of Projects',
      theme: AppTheme.lightTheme,
      scrollBehavior: NoStretchScrollBehavior(),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const LoginScreen();
    }

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get(),
      builder: (context, snapshot) {

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          FirebaseCrashlytics.instance.recordError(
            snapshot.error,
            StackTrace.current,
            fatal: false,
          );

          return const Scaffold(
            body: Center(child: Text("Something went wrong")),
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const CreateAccountRoleScreen();
        }

        final data = snapshot.data!.data();

        if (data == null) {
          return const CreateAccountRoleScreen();
        }

        final map = data as Map<String, dynamic>;
        final activeRole = map["activeRole"];

        if (activeRole == "explorer") {
          return const ExplorerHomeScreen();
        } else if (activeRole == "talent") {
          return const TalentHomeScreen();
        } else {
          return const CreateAccountRoleScreen();
        }
      },
    );
  }
}