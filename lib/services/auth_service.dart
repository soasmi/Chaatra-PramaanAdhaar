import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Email / Password ──────────────────────────────────────────────────────

  Future<UserCredential?> signInWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      final bool isAdmin = await _checkIfAdmin(credential.user?.email);

      if (!isAdmin) {
        await signOut();
        throw Exception(
            'Access Denied. You are not an authorized administrator.');
      }
      return credential;
    } catch (e) {
      rethrow;
    }
  }

  // ── Google Sign-In (web uses signInWithPopup; native uses the plugin) ─────

  Future<UserCredential?> signInWithGoogle() async {
    try {
      UserCredential userCredential;

      if (kIsWeb) {
        // Web: Use Firebase Auth popup — no GoogleSignIn plugin needed.
        final provider = GoogleAuthProvider();
        provider.addScope('email');
        userCredential = await _auth.signInWithPopup(provider);
      } else {
        // Native (Android / iOS).
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        if (googleUser == null) return null; // user cancelled

        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;
        final OAuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        userCredential = await _auth.signInWithCredential(credential);
      }

      final bool isAdmin = await _checkIfAdmin(userCredential.user?.email);
      if (!isAdmin) {
        await signOut();
        throw Exception(
            'Access Denied. You are not an authorized administrator.');
      }
      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  // ── Admin check ───────────────────────────────────────────────────────────

  /// Checks if [email] exists as a document ID in the `admins` collection.
  Future<bool> _checkIfAdmin(String? email) async {
    if (email == null) return false;
    try {
      final doc = await _db.collection('admins').doc(email).get();
      return doc.exists;
    } catch (_) {
      return false;
    }
  }

  // ── Sign out ──────────────────────────────────────────────────────────────

  Future<void> signOut() async {
    if (!kIsWeb) await _googleSignIn.signOut();
    await _auth.signOut();
  }

  User? get currentUser => _auth.currentUser;

  // ── Error mapping ─────────────────────────────────────────────────────────

  static String mapAuthError(Object e) {
    final msg = e.toString();

    // Our own access-denied sentinel.
    if (msg.contains('Access Denied') || msg.contains('not an authorized')) {
      return 'Access Denied. You are not an authorized administrator.';
    }

    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'user-not-found':
        case 'invalid-credential':
        case 'wrong-password':
          return 'Invalid email or password.';
        case 'invalid-email':
          return 'Enter a valid email address.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        case 'popup-closed-by-user':
          return 'Sign-in popup was closed. Please try again.';
        case 'popup-blocked':
          return 'Sign-in popup was blocked by the browser. Allow popups and try again.';
        default:
          return 'Authentication failed: ${e.message ?? e.code}';
      }
    }

    // Surface the actual message for any other unexpected exception.
    return 'Error: $msg';
  }
}
