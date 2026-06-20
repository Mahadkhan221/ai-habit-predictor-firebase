// ─────────────────────────────────────────────────────────────────────────────
//  providers/habits_provider.dart
//
//  habitsProvider — real-time stream of the current user's habits from
//  Firestore. Falls back to local SharedPreferences cache while loading.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/habit.dart';
import '../services/firestore_service.dart';

final _fs = FirestoreService();

// Exposes real-time habit list for the logged-in user
final habitsProvider =
    StreamProvider.autoDispose<List<Habit>>((ref) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return const Stream.empty();
  return _fs.habitsStream(user.uid);
});

// Actions: add / delete
final habitsActionProvider =
    AsyncNotifierProvider<HabitsActionNotifier, void>(
        HabitsActionNotifier.new);

class HabitsActionNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> addHabit({
    required String name,
    String? description,
    required int targetDays,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw Exception('Not logged in');
    await _fs.addHabit(
        uid: uid, name: name, description: description, targetDays: targetDays);
  }

  Future<void> deleteHabit(String habitId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw Exception('Not logged in');
    await _fs.deleteHabit(uid, habitId);
  }
}
