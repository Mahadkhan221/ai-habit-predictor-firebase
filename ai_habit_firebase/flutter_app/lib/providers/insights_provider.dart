// ─────────────────────────────────────────────────────────────────────────────
//  providers/insights_provider.dart
//
//  Computes a local AI-style prediction from the habit's log history.
//  No external API needed — runs entirely on device.
//
//  Algorithm:
//    1. Fetch last 30 logs
//    2. Compute completion rate over last 7 days
//    3. Compute completion rate over last 30 days
//    4. Weighted failure probability = (1 - rate7) * 0.7 + (1 - rate30) * 0.3
//    5. Map to risk level and generate a text explanation
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/habit_log.dart';
import 'logs_provider.dart';

class HabitInsight {
  final double failureProbability;
  final String riskLevel;
  final String explanation;
  final int completedLast7;
  final int completedLast30;

  HabitInsight({
    required this.failureProbability,
    required this.riskLevel,
    required this.explanation,
    required this.completedLast7,
    required this.completedLast30,
  });
}

final insightsProvider =
    Provider.autoDispose.family<HabitInsight?, String>((ref, habitId) {
  final logsAsync = ref.watch(logsProvider(habitId));
  final logs = logsAsync.valueOrNull;
  if (logs == null || logs.isEmpty) return null;
  return _compute(logs);
});

HabitInsight _compute(List<HabitLog> logs) {
  final now = DateTime.now();

  int done7 = 0, total7 = 0;
  int done30 = 0, total30 = 0;

  for (final log in logs) {
    final date = DateTime.tryParse(log.date);
    if (date == null) continue;
    final diff = now.difference(date).inDays;

    if (diff <= 30) {
      total30++;
      if (log.completed) done30++;
    }
    if (diff <= 7) {
      total7++;
      if (log.completed) done7++;
    }
  }

  final rate7 = total7 > 0 ? done7 / total7 : 0.0;
  final rate30 = total30 > 0 ? done30 / total30 : 0.0;
  final failProb = (1 - rate7) * 0.7 + (1 - rate30) * 0.3;

  String risk;
  String explanation;

  if (failProb < 0.3) {
    risk = 'low';
    explanation =
        'You are on a strong streak. Keep it up — consistency is your superpower.';
  } else if (failProb < 0.6) {
    risk = 'medium';
    explanation =
        'Your completion rate has been inconsistent recently. '
        'Try scheduling this habit at the same time every day.';
  } else {
    risk = 'high';
    explanation =
        'You have missed this habit frequently this week. '
        'Consider reducing the target or adding a reminder.';
  }

  return HabitInsight(
    failureProbability: failProb,
    riskLevel: risk,
    explanation: explanation,
    completedLast7: done7,
    completedLast30: done30,
  );
}
