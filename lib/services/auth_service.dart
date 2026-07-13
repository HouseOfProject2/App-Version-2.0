import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// =========================
  /// GOOGLE SIGN IN
  /// =========================
  Future<User?> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser =
        await GoogleSignIn().signIn();

    if (googleUser == null) return null;

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    UserCredential userCredential =
        await _auth.signInWithCredential(credential);

    final User user = userCredential.user!;

    await _createOrUpdateUser(user);

    return user;
  }

  /// =========================
  /// EMAIL SIGNUP (SAFE)
  /// =========================
  Future<User?> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    UserCredential userCredential =
        await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final User user = userCredential.user!;

    await _createOrUpdateUser(user);

    return user;
  }

  /// =========================
  /// CREATE OR UPDATE USER
  /// =========================
  Future<void> _createOrUpdateUser(User user) async {
    final docRef = _firestore.collection('users').doc(user.uid);

    final doc = await docRef.get();

    if (!doc.exists) {
      /// FIRST TIME USER (Google or Email)
      await docRef.set({
        "id": user.uid,
        "email": user.email ?? "",
        "username": user.displayName ?? "",
        "profileImage": user.photoURL ?? "",
        "roles": [],
        "activeRole": "",
        "skills": [],
        "languages": [],
        "bio": "",
        "portfolio": [],
        "compassionScore": 0,
        "totalReviews": 0,
        "createdAt": FieldValue.serverTimestamp(),
        "isProfileComplete": false,
      });
    }
  }

  /// =========================
  /// COMPLETE PROFILE (CRITICAL FIX)
  /// =========================
  Future<void> completeProfile({
    required String role,
    required String username,
    required String phone,
    List<String>? skills,
    List<String>? languages,
  }) async {
    final uid = _auth.currentUser!.uid;

    final docRef = _firestore.collection('users').doc(uid);

    await docRef.set({
      "username": username,
      "phone": phone,
      "roles": [role],
      "activeRole": role,
      "skills": skills ?? [],
      "languages": languages ?? [],
      "isProfileComplete": true,
    }, SetOptions(merge: true));
  }

  /// =========================
  /// GET CURRENT USER DOC
  /// =========================
  Future<DocumentSnapshot> getUserDoc() async {
    final uid = _auth.currentUser!.uid;
    return await _firestore.collection('users').doc(uid).get();
  }

  /// =========================
  /// LOGOUT
  /// =========================
  Future<void> logout() async {
    await GoogleSignIn().signOut();
    await _auth.signOut();
  }
}