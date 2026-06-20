// ─────────────────────────────────────────────────────────────────────────────
//  providers/logs_provider.dart
//
//  logsProvider(habitId) — real-time stream of the last 30 logs for a habit.
//  logActionProvider(habitId) — exposes the logHabit action.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/habit_log.dart';
import '../services/firestore_service.dart';

final _fs = FirestoreService();

final logsProvider =
    StreamProvider.autoDispose.family<List<HabitLog>, String>((ref, habitId) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return const Stream.empty();
  return _fs.logsStream(uid, habitId);
});

final logActionProvider =
    Provider.family<LogAction, String>((ref, habitId) => LogAction(habitId));

class LogAction {
  final String habitId;
  LogAction(this.habitId);

  Future<void> log({
    required String date,
    required bool completed,
    String? notes,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw Exception('Not logged in');
    await _fs.logHabit(
      uid: uid,
      habitId: habitId,
      date: date,
      completed: completed,
      notes: notes,
    );
  }
}
