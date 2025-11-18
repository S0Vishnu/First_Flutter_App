import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  final _auth = FirebaseAuth.instance;

  // -------------------------------
  // GOOGLE LOGIN: WEB + MOBILE
  // -------------------------------
  Future<User?> signInWithGoogle() async {
    if (kIsWeb) {
      // WEB POPUP LOGIN
      GoogleAuthProvider googleProvider = GoogleAuthProvider();
      googleProvider.addScope('email');
      final credential = await _auth.signInWithPopup(googleProvider);
      return credential.user;
    }

    // ANDROID / IOS LOGIN
    final googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) return null;

    final googleAuth = await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final result = await _auth.signInWithCredential(credential);
    return result.user;
  }

  // -------------------------------
  // GUEST LOGIN
  // -------------------------------
  Future<User?> signInAsGuest() async {
    final result = await _auth.signInAnonymously();
    return result.user;
  }

  // -------------------------------
  // LOGOUT
  // -------------------------------
  Future<void> signOut() async {
    if (!kIsWeb) {
      await GoogleSignIn().signOut();
    }
    await _auth.signOut();
  }
}
