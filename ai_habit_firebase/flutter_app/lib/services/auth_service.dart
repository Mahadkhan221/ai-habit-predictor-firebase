// ─────────────────────────────────────────────────────────────────────────────
//  services/auth_service.dart
//
//  Wraps Firebase Auth operations (sign up, sign in, sign out).
//  Also creates the user profile document in Firestore on first registration.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream of Firebase Auth state — emits User? whenever auth changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  // ── Sign up ───────────────────────────────────────────────────────────────

  Future<AppUser> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user!;

    // Update Firebase Auth display name
    await user.updateDisplayName(displayName.trim());

    // Create Firestore profile document
    final appUser = AppUser(
      uid: user.uid,
      email: email.trim(),
      displayName: displayName.trim(),
      createdAt: DateTime.now(),
    );
    await _db.collection('users').doc(user.uid).set(appUser.toFirestore());

    return appUser;
  }

  // ── Sign in ───────────────────────────────────────────────────────────────

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user!;
    final doc = await _db.collection('users').doc(user.uid).get();

    if (doc.exists) {
      return AppUser.fromFirestore(doc.data()!, user.uid);
    }

    // Fallback: create profile if missing (e.g. existing auth user)
    final appUser = AppUser(
      uid: user.uid,
      email: email.trim(),
      displayName: user.displayName ?? email.split('@')[0],
      createdAt: DateTime.now(),
    );
    await _db.collection('users').doc(user.uid).set(appUser.toFirestore());
    return appUser;
  }

  // ── Sign out ──────────────────────────────────────────────────────────────

  Future<void> signOut() => _auth.signOut();

  // ── Human-readable Firebase error messages ────────────────────────────────

  static String friendlyError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'This email is already registered. Try signing in instead.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'weak-password':
          return 'Password must be at least 6 characters.';
        case 'user-not-found':
          return 'No account found for this email.';
        case 'wrong-password':
          return 'Incorrect password. Please try again.';
        case 'too-many-requests':
          return 'Too many failed attempts. Please wait a moment.';
        case 'network-request-failed':
          return 'No internet connection. Please check your network.';
        case 'invalid-credential':
          return 'Incorrect email or password.';
        default:
          return e.message ?? 'Authentication error. Please try again.';
      }
    }
    return 'Unexpected error: $e';
  }
}
