// ─────────────────────────────────────────────────────────────────────────────
//  providers/auth_provider.dart
//
//  authStateProvider — streams Firebase Auth state (User? from firebase_auth).
//    Used by the router to decide whether to show login or dashboard.
//
//  authNotifierProvider — exposes sign-in/sign-up/sign-out actions to UI.
//    Holds the AppUser (our own model) when logged in.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';

final _authService = AuthService();

// Streams raw Firebase User — drives router redirect logic
final authStateProvider = StreamProvider<User?>((ref) {
  return _authService.authStateChanges;
});

// Exposes AppUser + actions (login / signup / logout)
final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, AppUser?>(() => AuthNotifier());

class AuthNotifier extends AsyncNotifier<AppUser?> {
  @override
  FutureOr<AppUser?> build() => null; // start as null (logged out)

  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _authService.signUp(
          email: email, password: password, displayName: displayName),
    );
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _authService.signIn(email: email, password: password),
    );
  }

  Future<void> signOut() async {
    await _authService.signOut();
    state = const AsyncData(null);
  }
}
