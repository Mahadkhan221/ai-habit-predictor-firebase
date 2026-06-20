// ─────────────────────────────────────────────────────────────────────────────
//  services/firestore_service.dart
//
//  All Firestore read/write operations for habits and logs.
//
//  Firestore structure:
//    users/
//      {uid}/
//        habits/
//          {habitId}/
//            logs/
//              {logId}
//
//  Local-first strategy:
//    Firestore SDK has built-in offline persistence (enabled by default on
//    mobile). Writes are queued and synced when connectivity returns.
//    We also cache the last-fetched habits list in SharedPreferences so the
//    app can show something even before the first Firestore response.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const _cacheKey = 'cached_habits';
  static const _uuid = Uuid();

  // ── Helpers ───────────────────────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> _habitsRef(String uid) =>
      _db.collection('users').doc(uid).collection('habits');

  CollectionReference<Map<String, dynamic>> _logsRef(
          String uid, String habitId) =>
      _habitsRef(uid).doc(habitId).collection('logs');

  // ── Habits ────────────────────────────────────────────────────────────────

  /// Returns a real-time stream of all habits for [uid].
  Stream<List<Habit>> habitsStream(String uid) {
    return _habitsRef(uid)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => Habit.fromFirestore(d.data(), d.id))
            .toList());
  }

  Future<List<Habit>> fetchHabitsOnce(String uid) async {
    final snap = await _habitsRef(uid).orderBy('createdAt').get();
    final habits =
        snap.docs.map((d) => Habit.fromFirestore(d.data(), d.id)).toList();
    await _cacheHabits(habits);
    return habits;
  }

  Future<List<Habit>> cachedHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => Habit.fromFirestore(e as Map<String, dynamic>, e['id']))
        .toList();
  }

  Future<void> _cacheHabits(List<Habit> habits) async {
    final prefs = await SharedPreferences.getInstance();
    final list = habits.map((h) => {...h.toFirestore(), 'id': h.id}).toList();
    await prefs.setString(_cacheKey, jsonEncode(list));
  }

  Future<Habit> addHabit({
    required String uid,
    required String name,
    String? description,
    required int targetDays,
  }) async {
    final id = _uuid.v4();
    final habit = Habit(
      id: id,
      userId: uid,
      name: name.trim(),
      description: description?.trim(),
      targetDays: targetDays,
      currentStreak: 0,
      longestStreak: 0,
      totalCompletions: 0,
      createdAt: DateTime.now(),
    );
    await _habitsRef(uid).doc(id).set(habit.toFirestore());
    return habit;
  }

  Future<void> deleteHabit(String uid, String habitId) async {
    // Delete all logs first (Firestore doesn't cascade-delete subcollections)
    final logs = await _logsRef(uid, habitId).get();
    final batch = _db.batch();
    for (final doc in logs.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_habitsRef(uid).doc(habitId));
    await batch.commit();
  }

  // ── Logs ──────────────────────────────────────────────────────────────────

  Stream<List<HabitLog>> logsStream(String uid, String habitId) {
    return _logsRef(uid, habitId)
        .orderBy('date', descending: true)
        .limit(30)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => HabitLog.fromFirestore(d.data(), d.id))
            .toList());
  }

  Future<void> logHabit({
    required String uid,
    required String habitId,
    required String date,
    required bool completed,
    String? notes,
  }) async {
    // Use date as document ID so each day can only have one entry per habit
    final logId = '${habitId}_$date';
    await _logsRef(uid, habitId).doc(logId).set({
      'habitId': habitId,
      'date': date,
      'completed': completed,
      'notes': notes,
      'createdAt': DateTime.now().toIso8601String(),
    });

    // Recompute streaks
    await _updateStreaks(uid, habitId);
  }

  Future<void> _updateStreaks(String uid, String habitId) async {
    // Fetch all completed logs ordered by date
    final snap = await _logsRef(uid, habitId)
        .where('completed', isEqualTo: true)
        .orderBy('date', descending: true)
        .get();

    final dates = snap.docs
        .map((d) => d.data()['date'] as String)
        .toList()
      ..sort((a, b) => b.compareTo(a)); // descending

    int currentStreak = 0;
    int longestStreak = 0;
    int streak = 0;
    String? prev;

    for (final dateStr in dates.reversed) {
      if (prev == null) {
        streak = 1;
      } else {
        final d = DateTime.parse(dateStr);
        final p = DateTime.parse(prev);
        final diff = d.difference(p).inDays;
        if (diff == 1) {
          streak++;
        } else {
          streak = 1;
        }
      }
      prev = dateStr;
      if (streak > longestStreak) longestStreak = streak;
    }

    // Current streak = streak from today backwards
    currentStreak = 0;
    DateTime cursor = DateTime.now();
    for (final dateStr in dates) {
      final d = DateTime.parse(dateStr);
      final diff = cursor.difference(d).inDays;
      if (diff <= 1) {
        currentStreak++;
        cursor = d;
      } else {
        break;
      }
    }

    await _habitsRef(uid).doc(habitId).update({
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'totalCompletions': snap.docs.length,
    });
  }
}
